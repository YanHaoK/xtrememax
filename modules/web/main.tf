resource "aws_cloudwatch_log_group" "web" {
  name              = "/${var.name}/wordpress"
  retention_in_days = 30
}
resource "aws_iam_role" "web" {
  name_prefix = "${var.name}-web-"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "ec2.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}
resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.web.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}
resource "aws_iam_role_policy" "app" {
  role = aws_iam_role.web.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = ["secretsmanager:GetSecretValue"], Resource = var.app_secret_arn },
      { Effect = "Allow", Action = ["elasticfilesystem:ClientMount", "elasticfilesystem:ClientWrite"], Resource = var.efs_arn,
      Condition = { StringEquals = { "elasticfilesystem:AccessPointArn" = var.efs_access_point_arn }, Bool = { "elasticfilesystem:AccessedViaMountTarget" = "true" } } },
      { Effect = "Allow", Action = ["logs:CreateLogStream", "logs:PutLogEvents"], Resource = "${aws_cloudwatch_log_group.web.arn}:*" }
    ]
  })
}
resource "aws_iam_instance_profile" "web" {
  name_prefix = "${var.name}-"
  role        = aws_iam_role.web.name
}
resource "aws_launch_template" "web" {
  name_prefix            = "${var.name}-"
  image_id               = var.ami_id
  instance_type          = var.instance_type
  update_default_version = true
  vpc_security_group_ids = [var.security_group_id]
  iam_instance_profile { arn = aws_iam_instance_profile.web.arn }
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "disabled"
  }
  monitoring { enabled = true }
  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      encrypted             = true
      volume_type           = "gp3"
      volume_size           = 20
      delete_on_termination = true
    }
  }
  user_data = base64encode(templatefile("${path.module}/templates/user-data.sh.tftpl", {
    region          = var.region
    image           = var.wordpress_image
    app_secret_arn  = var.app_secret_arn
    efs_id          = var.efs_id
    access_point_id = var.efs_access_point_id
    log_group       = aws_cloudwatch_log_group.web.name
    site_url        = var.site_url
    config_b64      = filebase64("${path.module}/templates/wp-config.php")
    health_b64      = filebase64("${path.module}/templates/healthz.php")
    apache_b64      = filebase64("${path.module}/templates/uploads.conf")
  }))
  tag_specifications {
    resource_type = "instance"
    tags          = { Name = var.name }
  }
  tag_specifications {
    resource_type = "volume"
    tags          = { Name = var.name }
  }
}
resource "aws_autoscaling_group" "web" {
  name                      = var.name
  min_size                  = 1
  max_size                  = 4
  desired_capacity          = var.desired_capacity
  vpc_zone_identifier       = var.subnet_ids
  target_group_arns         = [var.target_group_arn]
  health_check_type         = "ELB"
  health_check_grace_period = 900
  default_instance_warmup   = 300
  enabled_metrics           = ["GroupDesiredCapacity", "GroupInServiceInstances", "GroupMinSize", "GroupMaxSize"]
  wait_for_capacity_timeout = "20m"
  launch_template {
    id      = aws_launch_template.web.id
    version = tostring(aws_launch_template.web.latest_version)
  }
  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 100
      max_healthy_percentage = 200
      instance_warmup        = 300
      auto_rollback          = true
    }
  }
  tag {
    key                 = "Name"
    value               = var.name
    propagate_at_launch = true
  }
  lifecycle {
    ignore_changes = [desired_capacity]
  }
  depends_on = [aws_iam_role_policy.app, aws_iam_role_policy_attachment.ssm]
}
locals {
  scaling = {
    up   = { adjustment = 1, threshold = 80, comparison = "GreaterThanThreshold" }
    down = { adjustment = -1, threshold = 40, comparison = "LessThanThreshold" }
  }
}
resource "aws_autoscaling_policy" "cpu" {
  for_each               = local.scaling
  name                   = "${var.name}-cpu-${each.key}"
  autoscaling_group_name = aws_autoscaling_group.web.name
  policy_type            = "SimpleScaling"
  adjustment_type        = "ChangeInCapacity"
  scaling_adjustment     = each.value.adjustment
  cooldown               = 300
}
resource "aws_cloudwatch_metric_alarm" "cpu" {
  for_each            = local.scaling
  alarm_name          = "${var.name}-cpu-${each.key}"
  alarm_description   = "ASG average CPU ${each.value.comparison} ${each.value.threshold} for 30 consecutive one-minute periods"
  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 60
  evaluation_periods  = 30
  datapoints_to_alarm = 30
  threshold           = each.value.threshold
  comparison_operator = each.value.comparison
  treat_missing_data  = "notBreaching"
  dimensions          = { AutoScalingGroupName = aws_autoscaling_group.web.name }
  alarm_actions       = [aws_autoscaling_policy.cpu[each.key].arn]
}
