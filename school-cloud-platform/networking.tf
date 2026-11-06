locals {
  zones = { for index, az in var.availability_zones : tostring(index) => az }
  subnet_definitions = merge(
    { for key, az in local.zones : "public-${key}" => { cidr = cidrsubnet(var.vpc_cidr, 8, tonumber(key)), availability_zone = az, tier = "public", route_table_key = "public" } },
    { for key, az in local.zones : "app-${key}" => { cidr = cidrsubnet(var.vpc_cidr, 8, 10 + tonumber(key)), availability_zone = az, tier = "app", route_table_key = "app-${key}" } },
    { for key, az in local.zones : "data-${key}" => { cidr = cidrsubnet(var.vpc_cidr, 8, 20 + tonumber(key)), availability_zone = az, tier = "data", route_table_key = "data" } }
  )
  public_subnets    = { for key, az in local.zones : key => { id = module.network.subnet_ids["public-${key}"], cidr_block = local.subnet_definitions["public-${key}"].cidr } }
  app_subnets       = { for key, az in local.zones : key => { id = module.network.subnet_ids["app-${key}"], cidr_block = local.subnet_definitions["app-${key}"].cidr } }
  data_subnets      = { for key, az in local.zones : key => { id = module.network.subnet_ids["data-${key}"], cidr_block = local.subnet_definitions["data-${key}"].cidr } }
  public_subnet_ids = [for subnet in local.public_subnets : subnet.id]
  app_subnet_ids    = [for subnet in local.app_subnets : subnet.id]
  data_subnet_ids   = [for subnet in local.data_subnets : subnet.id]
}
module "network" {
  source       = "../modules/network"
  name         = local.prefix
  vpc_cidr     = var.vpc_cidr
  subnets      = local.subnet_definitions
  nat_gateways = { for key, az in local.zones : key => { subnet_key = "public-${key}" } if !var.single_nat_gateway || key == "0" }
  route_tables = merge({ public = { internet_gateway = true }, data = {} }, { for key, az in local.zones : "app-${key}" => { nat_gateway_key = var.single_nat_gateway ? "0" : key } })
  tags         = local.tags
}

# NACLs are stateless. Explicit ephemeral return paths are required.
# Security groups supply resource-level identity restrictions inside these CIDRs.
resource "aws_network_acl" "public" {
  vpc_id     = module.network.vpc_id
  subnet_ids = [for subnet in local.public_subnets : subnet.id]
  ingress {
    rule_no    = 100
    protocol   = "tcp"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 443
    to_port    = 443
  }
  ingress {
    rule_no    = 110
    protocol   = "tcp"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 1024
    to_port    = 65535
  }
  egress {
    rule_no    = 100
    protocol   = "tcp"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 443
    to_port    = 443
  }
  egress {
    rule_no    = 110
    protocol   = "tcp"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 1024
    to_port    = 65535
  }
  dynamic "egress" {
    for_each = local.app_subnets
    content {
      rule_no    = 200 + tonumber(egress.key)
      protocol   = "tcp"
      action     = "allow"
      cidr_block = egress.value.cidr_block
      from_port  = 80
      to_port    = 80
    }
  }
  tags = { Name = "${local.prefix}-public" }
}
resource "aws_network_acl" "app" {
  vpc_id     = module.network.vpc_id
  subnet_ids = [for subnet in local.app_subnets : subnet.id]
  dynamic "ingress" {
    for_each = local.public_subnets
    content {
      rule_no    = 100 + tonumber(ingress.key)
      protocol   = "tcp"
      action     = "allow"
      cidr_block = ingress.value.cidr_block
      from_port  = 80
      to_port    = 80
    }
  }
  ingress {
    rule_no    = 200
    protocol   = "tcp"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 1024
    to_port    = 65535
  }
  egress {
    rule_no    = 100
    protocol   = "tcp"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 443
    to_port    = 443
  }
  dynamic "egress" {
    for_each = local.data_subnets
    content {
      rule_no    = 200 + tonumber(egress.key)
      protocol   = "tcp"
      action     = "allow"
      cidr_block = egress.value.cidr_block
      from_port  = 3306
      to_port    = 3306
    }
  }
  dynamic "egress" {
    for_each = local.data_subnets
    content {
      rule_no    = 210 + tonumber(egress.key)
      protocol   = "tcp"
      action     = "allow"
      cidr_block = egress.value.cidr_block
      from_port  = 2049
      to_port    = 2049
    }
  }
  dynamic "egress" {
    for_each = local.public_subnets
    content {
      rule_no    = 300 + tonumber(egress.key)
      protocol   = "tcp"
      action     = "allow"
      cidr_block = egress.value.cidr_block
      from_port  = 1024
      to_port    = 65535
    }
  }
  tags = { Name = "${local.prefix}-app" }
}
resource "aws_network_acl" "data" {
  vpc_id     = module.network.vpc_id
  subnet_ids = [for subnet in local.data_subnets : subnet.id]
  dynamic "ingress" {
    for_each = local.app_subnets
    content {
      rule_no    = 100 + tonumber(ingress.key)
      protocol   = "tcp"
      action     = "allow"
      cidr_block = ingress.value.cidr_block
      from_port  = 3306
      to_port    = 3306
    }
  }
  dynamic "ingress" {
    for_each = local.app_subnets
    content {
      rule_no    = 200 + tonumber(ingress.key)
      protocol   = "tcp"
      action     = "allow"
      cidr_block = ingress.value.cidr_block
      from_port  = 2049
      to_port    = 2049
    }
  }
  dynamic "egress" {
    for_each = local.app_subnets
    content {
      rule_no    = 100 + tonumber(egress.key)
      protocol   = "tcp"
      action     = "allow"
      cidr_block = egress.value.cidr_block
      from_port  = 1024
      to_port    = 65535
    }
  }
  tags = { Name = "${local.prefix}-data" }
}
