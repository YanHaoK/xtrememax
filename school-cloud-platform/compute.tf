module "web" {
  source                    = "../modules/ec2-asg"
  name                      = local.prefix
  ami_id                    = var.ami_id
  instance_type             = var.instance_type
  subnet_ids                = local.app_subnet_ids
  security_group_ids        = [module.security_groups["web"].id]
  instance_profile_arn      = aws_iam_instance_profile.web.arn
  target_group_arns         = [module.alb.target_group_arn]
  min_size                  = 1
  max_size                  = 4
  desired_capacity          = var.desired_capacity
  minimum_healthy_targets   = var.desired_capacity
  health_check_type         = "ELB"
  health_check_grace_period = 900
  scaling_policies = {
    up   = { adjustment = 1, threshold = 80, comparison = "GreaterThanThreshold", period = 60, evaluation_periods = 30, cooldown = 300 }
    down = { adjustment = -1, threshold = 40, comparison = "LessThanThreshold", period = 60, evaluation_periods = 30, cooldown = 300 }
  }
  user_data = templatefile("${path.module}/templates/user-data.sh.tftpl", {
    region          = var.region
    image           = var.wordpress_image
    app_secret_arn  = aws_secretsmanager_secret.app.arn
    efs_id          = module.storage.file_system_id
    access_point_id = module.storage.access_point_ids["uploads"]
    log_group       = aws_cloudwatch_log_group.web.name
    site_url        = module.cdn.site_url
    config_b64      = filebase64("${path.module}/templates/wp-config.php")
    health_b64      = filebase64("${path.module}/templates/healthz.php")
    apache_b64      = filebase64("${path.module}/templates/uploads.conf")
  })
  tags       = local.tags
  depends_on = [module.network, module.storage, aws_lambda_invocation.bootstrap, aws_iam_role_policy.app, aws_iam_role_policy_attachment.ssm, aws_vpc_security_group_ingress_rule.efs, aws_vpc_security_group_egress_rule.efs, aws_vpc_security_group_ingress_rule.web, aws_vpc_security_group_egress_rule.alb_web, aws_vpc_security_group_egress_rule.https]
}
