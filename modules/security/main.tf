data "aws_ec2_managed_prefix_list" "cloudfront" {
  name = "com.amazonaws.global.cloudfront.origin-facing"
}
resource "aws_security_group" "alb" {
  name_prefix = "${var.name}-alb-"
  description = "CloudFront origin-facing HTTPS only"
  vpc_id      = var.vpc_id
}
resource "aws_security_group" "web" {
  name_prefix = "${var.name}-web-"
  description = "ALB to WordPress; no inbound administrative ports"
  vpc_id      = var.vpc_id
}
resource "aws_security_group" "db" {
  name_prefix = "${var.name}-db-"
  description = "MySQL from application and initializer only"
  vpc_id      = var.vpc_id
}
resource "aws_security_group" "efs" {
  name_prefix = "${var.name}-efs-"
  description = "EFS from web instances only"
  vpc_id      = var.vpc_id
}
resource "aws_security_group" "bootstrap" {
  name_prefix = "${var.name}-db-init-"
  description = "Database initializer Lambda; no ingress"
  vpc_id      = var.vpc_id
}
resource "aws_vpc_security_group_ingress_rule" "cloudfront" {
  security_group_id = aws_security_group.alb.id
  prefix_list_id    = data.aws_ec2_managed_prefix_list.cloudfront.id
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}
resource "aws_vpc_security_group_egress_rule" "alb_web" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.web.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
}
resource "aws_vpc_security_group_ingress_rule" "web" {
  security_group_id            = aws_security_group.web.id
  referenced_security_group_id = aws_security_group.alb.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
}
resource "aws_vpc_security_group_ingress_rule" "mysql" {
  for_each                     = { web = aws_security_group.web.id, bootstrap = aws_security_group.bootstrap.id }
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = each.value
  ip_protocol                  = "tcp"
  from_port                    = 3306
  to_port                      = 3306
}
resource "aws_vpc_security_group_egress_rule" "mysql" {
  for_each                     = { web = aws_security_group.web.id, bootstrap = aws_security_group.bootstrap.id }
  security_group_id            = each.value
  referenced_security_group_id = aws_security_group.db.id
  ip_protocol                  = "tcp"
  from_port                    = 3306
  to_port                      = 3306
}
resource "aws_vpc_security_group_ingress_rule" "efs" {
  security_group_id            = aws_security_group.efs.id
  referenced_security_group_id = aws_security_group.web.id
  ip_protocol                  = "tcp"
  from_port                    = 2049
  to_port                      = 2049
}
resource "aws_vpc_security_group_egress_rule" "efs" {
  security_group_id            = aws_security_group.web.id
  referenced_security_group_id = aws_security_group.efs.id
  ip_protocol                  = "tcp"
  from_port                    = 2049
  to_port                      = 2049
}
resource "aws_vpc_security_group_egress_rule" "https" {
  for_each          = { web = aws_security_group.web.id, bootstrap = aws_security_group.bootstrap.id }
  security_group_id = each.value
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  description       = "AWS APIs and HTTPS package/image downloads through NAT"
}
