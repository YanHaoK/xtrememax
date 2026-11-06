resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = merge(var.tags, { Name = var.name })
}
resource "aws_default_security_group" "this" {
  vpc_id = aws_vpc.this.id
  tags   = merge(var.tags, { Name = "${var.name}-default-deny" })
}
resource "aws_internet_gateway" "this" {
  count  = var.create_internet_gateway ? 1 : 0
  vpc_id = aws_vpc.this.id
  tags   = merge(var.tags, { Name = var.name })
}
resource "aws_subnet" "this" {
  for_each                = var.subnets
  vpc_id                  = aws_vpc.this.id
  availability_zone       = each.value.availability_zone
  cidr_block              = each.value.cidr
  map_public_ip_on_launch = each.value.assign_public_ip
  tags                    = merge(var.tags, { Name = "${var.name}-${each.key}", Tier = each.value.tier })
}
resource "aws_eip" "nat" {
  for_each = var.nat_gateways
  domain   = "vpc"
  tags     = merge(var.tags, { Name = "${var.name}-nat-${each.key}" })
}
resource "aws_nat_gateway" "this" {
  for_each      = var.nat_gateways
  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.this[each.value.subnet_key].id
  depends_on    = [aws_internet_gateway.this]
  tags          = merge(var.tags, { Name = "${var.name}-${each.key}" })
  lifecycle {
    precondition {
      condition     = try(var.route_tables[var.subnets[each.value.subnet_key].route_table_key].internet_gateway, false)
      error_message = "A NAT gateway must be placed in a subnet whose route table reaches the internet gateway."
    }
  }
}
resource "aws_route_table" "this" {
  for_each = var.route_tables
  vpc_id   = aws_vpc.this.id
  # Keep isolated route tables explicitly managed with no external routes.
  route = each.value.internet_gateway ? [{
    cidr_block                 = "0.0.0.0/0", gateway_id = aws_internet_gateway.this[0].id,
    nat_gateway_id             = null, carrier_gateway_id = null, core_network_arn = null,
    destination_prefix_list_id = null, egress_only_gateway_id = null, ipv6_cidr_block = null,
    local_gateway_id           = null, network_interface_id = null, transit_gateway_id = null,
    vpc_endpoint_id            = null, vpc_peering_connection_id = null, odb_network_arn = null
    }] : each.value.nat_gateway_key != null ? [{
    cidr_block                 = "0.0.0.0/0", nat_gateway_id = aws_nat_gateway.this[each.value.nat_gateway_key].id,
    gateway_id                 = null, carrier_gateway_id = null, core_network_arn = null,
    destination_prefix_list_id = null, egress_only_gateway_id = null, ipv6_cidr_block = null,
    local_gateway_id           = null, network_interface_id = null, transit_gateway_id = null,
    vpc_endpoint_id            = null, vpc_peering_connection_id = null, odb_network_arn = null
  }] : []
  tags = merge(var.tags, { Name = "${var.name}-${each.key}" })
}
resource "aws_route_table_association" "this" {
  for_each       = var.subnets
  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = aws_route_table.this[each.value.route_table_key].id
}
