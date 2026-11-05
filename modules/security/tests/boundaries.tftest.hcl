mock_provider "aws" {}
variables {
  name   = "test-school"
  vpc_id = "vpc-0123456789abcdef0"
}
run "restricted_ports" {
  command = plan
  assert {
    condition     = aws_vpc_security_group_ingress_rule.cloudfront.from_port == 443 && aws_vpc_security_group_ingress_rule.cloudfront.to_port == 443
    error_message = "Only CloudFront HTTPS may reach the ALB."
  }
  assert {
    condition     = length(aws_vpc_security_group_ingress_rule.mysql) == 2 && alltrue([for rule in aws_vpc_security_group_ingress_rule.mysql : rule.from_port == 3306 && rule.to_port == 3306])
    error_message = "MySQL ingress must only cover the application and initializer."
  }
  assert {
    condition     = aws_vpc_security_group_ingress_rule.web.from_port == 80 && aws_vpc_security_group_ingress_rule.efs.from_port == 2049
    error_message = "Web and storage ingress must stay on their intended ports."
  }
}
