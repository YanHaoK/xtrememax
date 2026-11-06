terraform {
  required_version = ">= 1.11, < 2.0"
  required_providers { aws = { source = "hashicorp/aws", version = "~> 6.0" } }
}
provider "aws" { region = "ap-southeast-2" }
variable "ami_id" {
  type        = string
  description = "Reviewed x86_64 AL2023 AMI."
}
variable "vpc_id" {
  type        = string
  description = "Existing VPC."
}
variable "subnet_ids" {
  type        = list(string)
  description = "Existing private fleet subnets."
}
variable "alb_subnet_ids" {
  type        = list(string)
  description = "Existing public subnets for the internet-facing ALB."
}
variable "certificate_arn" {
  type        = string
  description = "Existing issued Sydney ACM certificate."
}
variable "instance_profile_arn" {
  type        = string
  description = "Existing profile, e.g. SSM-only; no application secrets required."
}
variable "client_cidr" {
  type        = string
  description = "Network permitted to reach the example HTTPS service."
}
module "ingress" {
  source        = "../../modules/security-group"
  name          = "http-example-ingress"
  vpc_id        = var.vpc_id
  ingress_rules = { https = { from_port = 443, to_port = 443, cidr_ipv4 = var.client_cidr } }
  egress_rules  = { service = { from_port = 8080, to_port = 8080, referenced_security_group_id = module.service.id } }
}
module "service" {
  source        = "../../modules/security-group"
  name          = "http-example-service"
  vpc_id        = var.vpc_id
  ingress_rules = { http = { from_port = 8080, to_port = 8080, referenced_security_group_id = module.ingress.id } }
}
module "alb" {
  source             = "../../modules/alb"
  name               = "http-service-example"
  vpc_id             = var.vpc_id
  subnet_ids         = var.alb_subnet_ids
  security_group_ids = [module.ingress.id]
  certificate_arn    = var.certificate_arn
  target_port        = 8080
  health_check_path  = "/ready"
}
resource "aws_lb_listener_rule" "service" {
  listener_arn = module.alb.listener_arn
  priority     = 100
  condition {
    path_pattern { values = ["/*"] }
  }
  action {
    type             = "forward"
    target_group_arn = module.alb.target_group_arn
  }
}
module "fleet" {
  source                  = "../../modules/ec2-asg"
  name                    = "http-service-example"
  ami_id                  = var.ami_id
  instance_type           = "t3.small"
  subnet_ids              = var.subnet_ids
  security_group_ids      = [module.service.id]
  instance_profile_arn    = var.instance_profile_arn
  target_group_arns       = [module.alb.target_group_arn]
  min_size                = 1
  max_size                = 3
  desired_capacity        = 1
  health_check_type       = "ELB"
  minimum_healthy_targets = 1
  user_data               = file("${path.module}/user-data.sh")
  scaling_policies        = { grow = { adjustment = 1, threshold = 65, comparison = "GreaterThanThreshold", evaluation_periods = 5 }, shrink = { adjustment = -1, threshold = 25, comparison = "LessThanThreshold", evaluation_periods = 10 } }
  depends_on              = [aws_lb_listener_rule.service]
}
