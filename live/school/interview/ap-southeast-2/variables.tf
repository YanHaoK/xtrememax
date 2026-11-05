variable "aws_account_id" {
  description = "Expected 12-digit AWS account; provider refuses credentials for a different account."
  type        = string
  validation {
    condition     = can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "Set the intended 12-digit AWS account ID."
  }
}
variable "name" {
  description = "Short resource prefix, reused by all modules."
  type        = string
  default     = "school"
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,14}$", var.name))
    error_message = "Use 2-15 lowercase letters, digits or hyphens, starting with a letter."
  }
}
variable "environment" {
  description = "Environment label; use separate state per environment."
  type        = string
  default     = "interview"
  validation {
    condition     = contains(["interview", "dev", "staging", "prod"], var.environment)
    error_message = "Use interview, dev, staging or prod."
  }
}
variable "region" {
  description = "AWS region for all regional resources."
  type        = string
  default     = "ap-southeast-2"
}
variable "tags" {
  description = "Additional organization tags."
  type        = map(string)
  default     = {}
}
variable "vpc_cidr" {
  description = "IPv4 /16 network; subnet offsets are stable across environments."
  type        = string
  default     = "10.42.0.0/16"
  validation {
    condition     = can(cidrnetmask(var.vpc_cidr)) && endswith(var.vpc_cidr, "/16")
    error_message = "Provide a valid IPv4 /16 CIDR."
  }
}
variable "availability_zones" {
  description = "Two distinct AZs in region; explicit inputs avoid hidden discovery."
  type        = list(string)
  default     = ["ap-southeast-2a", "ap-southeast-2b"]
  validation {
    condition     = length(var.availability_zones) == 2 && length(distinct(var.availability_zones)) == 2
    error_message = "Provide exactly two distinct availability zones."
  }
}
variable "single_nat_gateway" {
  description = "Cost-saving switch; false gives each AZ independent outbound connectivity."
  type        = bool
  default     = false
}
variable "origin_domain_name" {
  description = "Owned DNS name for ALB TLS, e.g. origin.school.example.org. Placeholder is plan-only."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]+\\.[a-z]{2,}$", var.origin_domain_name))
    error_message = "Provide a lowercase DNS hostname."
  }
}
variable "hosted_zone_id" {
  description = "Existing public Route 53 zone ID. Null: output records for external DNS, then validate manually."
  type        = string
  default     = null
  nullable    = true
}
variable "setup_mode" {
  description = "Protect the uninitialized WordPress installer with a temporary CloudFront Basic Auth gate. Disable after creating the administrator."
  type        = bool
  default     = true
}
variable "ami_id" {
  description = "Pinned x86_64 Amazon Linux 2023 AMI with SSM agent. Resolve and record before a real plan."
  type        = string
  validation {
    condition     = can(regex("^ami-[a-f0-9]{17}$", var.ami_id))
    error_message = "Provide an AMI ID with 17 hex digits."
  }
}
variable "wordpress_image" {
  description = "Official Docker WordPress Apache image pinned by sha256 digest; architecture must include amd64."
  type        = string
  validation {
    condition     = can(regex("^wordpress@sha256:[a-f0-9]{64}$", var.wordpress_image))
    error_message = "Pin the official WordPress image as wordpress@sha256:<64 hex characters>."
  }
}
variable "instance_type" {
  description = "x86_64 EC2 type for the WordPress container."
  type        = string
  default     = "t3.small"
}
variable "desired_capacity" {
  description = "Initial fleet size; 2 maintains active capacity in both AZs. ASG owns subsequent changes."
  type        = number
  default     = 2
  validation {
    condition     = var.desired_capacity >= 1 && var.desired_capacity <= 4 && floor(var.desired_capacity) == var.desired_capacity
    error_message = "Initial capacity must be an integer from 1 to 4."
  }
}
variable "db_instance_class" {
  description = "RDS MySQL instance class."
  type        = string
  default     = "db.t4g.micro"
}
variable "db_multi_az" {
  description = "Enable standby database in a second AZ."
  type        = bool
  default     = true
}
variable "deletion_protection" {
  description = "Protect database and ALB; turn off explicitly before an approved teardown."
  type        = bool
  default     = true
}
variable "bootstrap_zip_path" {
  description = "Prepared database initializer package; run python scripts/prepare.py first."
  type        = string
  default     = "../../../../build/db-bootstrap.zip"
}
