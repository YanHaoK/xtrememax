variable "name" {
  description = "Resource name prefix."
  type        = string
}

variable "region" {
  description = "AWS region for runtime API calls."
  type        = string
}

variable "ami_id" {
  description = "Pinned x86_64 AL2023 AMI ID."
  type        = string
}

variable "wordpress_image" {
  description = "Pinned official WordPress Apache image digest."
  type        = string
}

variable "instance_type" {
  description = "x86_64 EC2 instance type."
  type        = string
}

variable "subnet_ids" {
  description = "Private application subnets."
  type        = list(string)
}

variable "security_group_id" {
  description = "Application security group."
  type        = string
}

variable "target_group_arn" {
  description = "ALB target group ARN."
  type        = string
}

variable "site_url" {
  description = "Canonical HTTPS website URL."
  type        = string
}

variable "desired_capacity" {
  description = "Initial capacity; autoscaling owns later adjustments."
  type        = number
}

variable "app_secret_arn" {
  description = "Only the schema-scoped application secret, never the master secret."
  type        = string
}

variable "efs_id" {
  description = "Uploads filesystem ID."
  type        = string
}

variable "efs_arn" {
  description = "Uploads filesystem ARN for IAM."
  type        = string
}

variable "efs_access_point_id" {
  description = "Access point for mounting."
  type        = string
}

variable "efs_access_point_arn" {
  description = "Access point ARN for IAM conditions."
  type        = string
}
