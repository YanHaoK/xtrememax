variable "name" {
  type        = string
  description = "Load balancer identifier (maximum 32 characters)."
  validation {
    condition     = length(var.name) <= 32
    error_message = "ALB name must fit the AWS 32-character limit."
  }
}

variable "vpc_id" {
  type        = string
  description = "VPC for targets."
}

variable "subnet_ids" {
  type        = list(string)
  description = "At least two load-balancer subnets."
  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "ALB requires at least two AZ subnets."
  }
}

variable "security_group_ids" {
  type        = list(string)
  description = "Load-balancer security group IDs."
}

variable "internal" {
  type        = bool
  description = "Use an internal rather than internet-facing ALB."
  default     = false
}

variable "certificate_arn" {
  type        = string
  description = "Issued regional ACM certificate for the HTTPS listener."
}

variable "deletion_protection" {
  type        = bool
  description = "Protect ALB from deletion."
  default     = true
}

variable "target_port" {
  type        = number
  description = "Application target port."
  validation {
    condition     = var.target_port >= 1 && var.target_port <= 65535
    error_message = "Use a valid TCP port."
  }
}

variable "target_protocol" {
  type        = string
  description = "Application target protocol."
  default     = "HTTP"
  validation {
    condition     = contains(["HTTP", "HTTPS"], var.target_protocol)
    error_message = "Use HTTP or HTTPS."
  }
}

variable "target_name_prefix" {
  type        = string
  description = "Short target group name prefix."
  default     = "app-"
  validation {
    condition     = length(var.target_name_prefix) <= 6
    error_message = "Target name prefix must be at most six characters."
  }
}

variable "health_check_path" {
  type        = string
  description = "Application-owned readiness endpoint."
  validation {
    condition     = startswith(var.health_check_path, "/")
    error_message = "Health-check path must be absolute."
  }
}

variable "health_check_matcher" {
  type        = string
  description = "Successful HTTP response codes."
  default     = "200"
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources created by this module."
  default     = {}
}
