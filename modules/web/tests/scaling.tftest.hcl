mock_provider "aws" {}
variables {
  name                 = "test-school"
  region               = "ap-southeast-1"
  ami_id               = "ami-0123456789abcdef0"
  wordpress_image      = "wordpress@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  instance_type        = "t3.small"
  subnet_ids           = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  security_group_id    = "sg-0123456789abcdef0"
  target_group_arn     = "arn:aws:elasticloadbalancing:ap-southeast-1:123456789012:targetgroup/test/0123456789abcdef"
  site_url             = "https://test.cloudfront.net"
  desired_capacity     = 2
  app_secret_arn       = "arn:aws:secretsmanager:ap-southeast-1:123456789012:secret:wordpress-AbCdEf"
  efs_id               = "fs-0123456789abcdef0"
  efs_arn              = "arn:aws:elasticfilesystem:ap-southeast-1:123456789012:file-system/fs-0123456789abcdef0"
  efs_access_point_id  = "fsap-0123456789abcdef0"
  efs_access_point_arn = "arn:aws:elasticfilesystem:ap-southeast-1:123456789012:access-point/fsap-0123456789abcdef0"
}
run "scaling_and_runtime_security" {
  command = plan
  assert {
    condition     = aws_autoscaling_group.web.min_size == 1 && aws_autoscaling_group.web.max_size == 4 && aws_autoscaling_group.web.desired_capacity == 2
    error_message = "Fleet must start at 2 and stay within the required 1-4 bounds."
  }
  assert {
    condition     = alltrue([for alarm in aws_cloudwatch_metric_alarm.cpu : alarm.period == 60 && alarm.evaluation_periods == 30 && alarm.datapoints_to_alarm == 30 && alarm.treat_missing_data == "notBreaching"])
    error_message = "Both scaling alarms must require 30 one-minute breaches and ignore missing data."
  }
  assert {
    condition     = aws_cloudwatch_metric_alarm.cpu["up"].threshold == 80 && aws_cloudwatch_metric_alarm.cpu["up"].comparison_operator == "GreaterThanThreshold" && aws_cloudwatch_metric_alarm.cpu["down"].threshold == 40 && aws_cloudwatch_metric_alarm.cpu["down"].comparison_operator == "LessThanThreshold"
    error_message = "CPU threshold boundaries must be strictly >80 and <40."
  }
  assert {
    condition     = aws_autoscaling_policy.cpu["up"].scaling_adjustment == 1 && aws_autoscaling_policy.cpu["down"].scaling_adjustment == -1
    error_message = "Scale by one instance in the correct direction."
  }
  assert {
    condition     = aws_launch_template.web.metadata_options[0].http_tokens == "required" && aws_launch_template.web.metadata_options[0].http_put_response_hop_limit == 1
    error_message = "Require IMDSv2 and keep container access to metadata blocked."
  }
}
