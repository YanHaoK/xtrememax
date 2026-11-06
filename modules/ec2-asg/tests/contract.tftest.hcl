mock_provider "aws" {}
variables {
  name                 = "example-workers"
  ami_id               = "ami-0123456789abcdef0"
  instance_type        = "t3.small"
  subnet_ids           = ["subnet-0123456789abcdef0"]
  security_group_ids   = ["sg-0123456789abcdef0"]
  instance_profile_arn = "arn:aws:iam::123456789012:instance-profile/example"
  min_size             = 2
  max_size             = 6
  desired_capacity     = 2
  user_data            = "#!/bin/bash\necho service"
  scaling_policies     = { add = { adjustment = 2, threshold = 65, comparison = "GreaterThanThreshold", period = 60, evaluation_periods = 5 } }
}
run "capability_contract" {
  command = plan
  assert {
    condition     = aws_autoscaling_group.web.min_size == 2 && aws_autoscaling_group.web.max_size == 6 && aws_autoscaling_group.web.min_elb_capacity == 0
    error_message = "Fleet bounds and target-readiness wait must be caller-controlled."
  }
  assert {
    condition     = aws_cloudwatch_metric_alarm.cpu["add"].threshold == 65 && aws_cloudwatch_metric_alarm.cpu["add"].evaluation_periods == 5 && aws_autoscaling_policy.cpu["add"].scaling_adjustment == 2
    error_message = "Scaling must not contain consumer-specific thresholds."
  }
  assert {
    condition     = aws_launch_template.web.metadata_options[0].http_tokens == "required" && aws_launch_template.web.metadata_options[0].http_put_response_hop_limit == 1
    error_message = "Require IMDSv2 with container metadata isolation."
  }
}
