mock_provider "aws" {}
variables {
  name               = "test-school"
  vpc_cidr           = "10.42.0.0/16"
  availability_zones = ["ap-southeast-1a", "ap-southeast-1b"]
  single_nat_gateway = false
}
run "two_az_isolation" {
  command = plan
  assert {
    condition     = length(aws_subnet.public) == 2 && length(aws_subnet.app) == 2 && length(aws_subnet.data) == 2 && length(aws_nat_gateway.this) == 2
    error_message = "Each tier must span two AZs, each with an independent NAT path."
  }
  assert {
    condition     = length(aws_route_table.data.route) == 0
    error_message = "Data subnets must not have a default internet route."
  }
  assert {
    condition     = alltrue([for subnet in aws_subnet.app : !subnet.map_public_ip_on_launch]) && alltrue([for subnet in aws_subnet.data : !subnet.map_public_ip_on_launch])
    error_message = "Private subnets must not auto-assign public IP addresses."
  }
  assert {
    condition     = length(aws_network_acl.data.ingress) == 4 && length(aws_network_acl.data.egress) == 2
    error_message = "Data NACL must explicitly permit DB/NFS from apps and ephemeral return traffic."
  }
}
run "cost_profile" {
  command = plan
  variables { single_nat_gateway = true }
  assert {
    condition     = length(aws_nat_gateway.this) == 1 && length(aws_subnet.app) == 2
    error_message = "Cost profile changes NAT count, not the two-AZ subnet layout."
  }
}
