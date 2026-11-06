mock_provider "aws" {}
variables {
  name         = "example-network"
  vpc_cidr     = "10.80.0.0/16"
  subnets      = { entry = { cidr = "10.80.1.0/24", availability_zone = "ap-southeast-2a", tier = "entry", route_table_key = "internet" }, worker = { cidr = "10.80.2.0/24", availability_zone = "ap-southeast-2b", tier = "worker", route_table_key = "internal" } }
  route_tables = { internet = { internet_gateway = true }, internal = {} }
}
run "capability_contract" {
  command = plan
  assert {
    condition     = length(aws_subnet.this) == 2 && length(aws_nat_gateway.this) == 0
    error_message = "Caller defines subnet layout; NAT is optional."
  }
  assert {
    condition     = length(aws_route_table.this["internal"].route) == 0
    error_message = "Isolated table must have no external routes."
  }
  assert {
    condition     = alltrue([for subnet in aws_subnet.this : subnet.map_public_ip_on_launch == false])
    error_message = "Public IP assignment must be opt-in."
  }
}
run "optional_nat_route" {
  command = plan
  variables {
    nat_gateways = { egress = { subnet_key = "entry" } }
    route_tables = { internet = { internet_gateway = true }, internal = { nat_gateway_key = "egress" } }
  }
  assert {
    condition     = length(aws_nat_gateway.this) == 1 && length(aws_route_table.this["internal"].route) == 1
    error_message = "A caller can enable NAT egress without changing subnet definitions or module code."
  }
}
