locals {
  prefix = "${var.name}-${var.environment}"
  tags   = merge(var.tags, { Project = var.name, Environment = var.environment, ManagedBy = "Terraform" })
}
