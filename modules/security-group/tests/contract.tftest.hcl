mock_provider "aws" {}
variables {
  name          = "example-service"
  vpc_id        = "vpc-0123456789abcdef0"
  ingress_rules = { api = { from_port = 8080, to_port = 8080, cidr_ipv4 = "10.80.0.0/16" } }
  egress_rules  = { tls = { from_port = 443, to_port = 443, prefix_list_id = "pl-0123456789abcdef0" } }
}
run "capability_contract" {
  command = plan
  assert {
    condition     = aws_vpc_security_group_ingress_rule.this["api"].from_port == 8080
    error_message = "Application port must come from the caller."
  }
  assert {
    condition     = aws_vpc_security_group_egress_rule.this["tls"].prefix_list_id == "pl-0123456789abcdef0"
    error_message = "Managed prefix-list selectors must remain available."
  }
}
run "reject_ambiguous_selector" {
  command = plan
  variables {
    ingress_rules = { ambiguous = { from_port = 8080, to_port = 8080, cidr_ipv4 = "10.80.0.0/16", referenced_security_group_id = "sg-0123456789abcdef0" } }
  }
  expect_failures = [var.ingress_rules]
}
