data "aws_ec2_managed_prefix_list" "cloudfront" {
  name = "com.amazonaws.global.cloudfront.origin-facing"
}

locals {
  security_groups = {
    alb       = { suffix = "alb", description = "CloudFront origin-facing HTTPS only" }
    web       = { suffix = "web", description = "ALB to WordPress; no inbound administrative ports" }
    db        = { suffix = "db", description = "MySQL from application and initializer only" }
    efs       = { suffix = "efs", description = "EFS from web instances only" }
    bootstrap = { suffix = "db-init", description = "Database initializer Lambda; no ingress" }
  }
}
module "security_groups" {
  source      = "../modules/security-group"
  for_each    = local.security_groups
  name        = "${local.prefix}-${each.value.suffix}"
  description = each.value.description
  vpc_id      = module.network.vpc_id
  tags        = local.tags
}
# Relationships stay here to avoid circular dependencies between generic group modules.
resource "aws_vpc_security_group_ingress_rule" "cloudfront" {
  security_group_id = module.security_groups["alb"].id
  prefix_list_id    = data.aws_ec2_managed_prefix_list.cloudfront.id
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}
resource "aws_vpc_security_group_egress_rule" "alb_web" {
  security_group_id            = module.security_groups["alb"].id
  referenced_security_group_id = module.security_groups["web"].id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
}
resource "aws_vpc_security_group_ingress_rule" "web" {
  security_group_id            = module.security_groups["web"].id
  referenced_security_group_id = module.security_groups["alb"].id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
}
resource "aws_vpc_security_group_ingress_rule" "mysql" {
  for_each                     = { web = module.security_groups["web"].id, bootstrap = module.security_groups["bootstrap"].id }
  security_group_id            = module.security_groups["db"].id
  referenced_security_group_id = each.value
  ip_protocol                  = "tcp"
  from_port                    = 3306
  to_port                      = 3306
}
resource "aws_vpc_security_group_egress_rule" "mysql" {
  for_each                     = { web = module.security_groups["web"].id, bootstrap = module.security_groups["bootstrap"].id }
  security_group_id            = each.value
  referenced_security_group_id = module.security_groups["db"].id
  ip_protocol                  = "tcp"
  from_port                    = 3306
  to_port                      = 3306
}
resource "aws_vpc_security_group_ingress_rule" "efs" {
  security_group_id            = module.security_groups["efs"].id
  referenced_security_group_id = module.security_groups["web"].id
  ip_protocol                  = "tcp"
  from_port                    = 2049
  to_port                      = 2049
}
resource "aws_vpc_security_group_egress_rule" "efs" {
  security_group_id            = module.security_groups["web"].id
  referenced_security_group_id = module.security_groups["efs"].id
  ip_protocol                  = "tcp"
  from_port                    = 2049
  to_port                      = 2049
}
resource "aws_vpc_security_group_egress_rule" "https" {
  for_each          = { web = module.security_groups["web"].id, bootstrap = module.security_groups["bootstrap"].id }
  security_group_id = each.value
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  description       = "AWS APIs and HTTPS package/image downloads through NAT"
}
