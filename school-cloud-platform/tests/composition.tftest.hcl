mock_provider "aws" {}
mock_provider "random" {}
variables {
  aws_account_id     = "123456789012"
  origin_domain_name = "origin.school.example.org"
  ami_id             = "ami-0123456789abcdef0"
  wordpress_image    = "wordpress@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
}
run "complete_root_plan_with_mocks" {
  command = plan
  assert {
    condition     = module.web.capacity.minimum == 1 && module.web.capacity.maximum == 4 && module.web.capacity.healthy_targets == var.desired_capacity
    error_message = "School fleet must retain its 1-4 bounds and healthy-target wait."
  }
  assert {
    condition     = module.web.cpu_alarms["up"].threshold == 80 && module.web.cpu_alarms["up"].comparison == "GreaterThanThreshold" && module.web.cpu_alarms["up"].adjustment == 1 && module.web.cpu_alarms["down"].threshold == 40 && module.web.cpu_alarms["down"].comparison == "LessThanThreshold" && module.web.cpu_alarms["down"].adjustment == -1 && alltrue([for alarm in module.web.cpu_alarms : alarm.period == 60 && alarm.evaluation_periods == 30])
    error_message = "Assessment scaling thresholds, directions and sustained periods must be exact."
  }
  assert {
    condition     = aws_vpc_security_group_ingress_rule.mysql["web"].from_port == 3306 && aws_vpc_security_group_ingress_rule.efs.from_port == 2049 && aws_vpc_security_group_ingress_rule.cloudfront.from_port == 443 && aws_vpc_security_group_ingress_rule.cloudfront.cidr_ipv4 == null
    error_message = "Service ports and CloudFront prefix-list restriction must remain explicit."
  }
}
run "reject_unpinned_image" {
  command = plan
  variables { wordpress_image = "wordpress:latest" }
  expect_failures = [var.wordpress_image]
}
run "reject_capacity_outside_requirement" {
  command = plan
  variables { desired_capacity = 5 }
  expect_failures = [var.desired_capacity]
}
run "reject_invalid_account_id" {
  command = plan
  variables { aws_account_id = "not-an-account" }
  expect_failures = [var.aws_account_id]
}
