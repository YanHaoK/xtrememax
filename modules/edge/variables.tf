variable "name" {
  description = "ALB name and resource prefix; at most 32 characters."
  type        = string
}
variable "setup_mode" {
  description = "Keep the uninitialized website behind a temporary Basic Auth gate."
  type        = bool
  default     = true
}

variable "vpc_id" {
  description = "Target group VPC."
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnets across two AZs."
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "ALB security group."
  type        = string
}

variable "origin_domain_name" {
  description = "Owned DNS hostname for the HTTPS origin."
  type        = string
}

variable "hosted_zone_id" {
  description = "Existing public Route 53 zone ID, or null for external DNS."
  type        = string
}

variable "deletion_protection" {
  description = "Protect ALB from deletion."
  type        = bool
}
