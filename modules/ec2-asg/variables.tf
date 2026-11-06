variable "name" {
  type        = string
  description = "Resource name prefix."
}

variable "ami_id" {
  type        = string
  description = "Reviewed AMI matching the chosen instance architecture."
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type."
}

variable "subnet_ids" {
  type        = list(string)
  description = "Fleet subnets."
}

variable "security_group_ids" {
  type        = list(string)
  description = "Caller-owned fleet security groups."
}

variable "instance_profile_arn" {
  type        = string
  description = "Caller-managed EC2 instance profile ARN."
}

variable "user_data" {
  type        = string
  description = "Rendered startup instructions; never include plaintext credentials."
  default     = ""
}

variable "target_group_arns" {
  type        = list(string)
  description = "Optional application load-balancer target groups."
  default     = []
}

variable "min_size" {
  type        = number
  description = "Minimum fleet capacity."
}

variable "max_size" {
  type        = number
  description = "Maximum fleet capacity."
  validation {
    condition     = var.min_size >= 0 && var.max_size >= var.min_size
    error_message = "Capacity bounds must be ordered and nonnegative."
  }
}

variable "desired_capacity" {
  type        = number
  description = "Initial capacity; later scaling changes are not overwritten."
  validation {
    condition     = var.desired_capacity >= var.min_size && var.desired_capacity <= var.max_size
    error_message = "Initial capacity must be within the configured bounds."
  }
}

variable "health_check_type" {
  type        = string
  description = "EC2 or ELB health checks."
  default     = "EC2"
  validation {
    condition     = contains(["EC2", "ELB"], var.health_check_type)
    error_message = "Use EC2 or ELB health checks."
  }
}

variable "health_check_grace_period" {
  type        = number
  description = "Startup grace period in seconds."
  default     = 300
}

variable "minimum_healthy_targets" {
  type        = number
  description = "Initial healthy ELB target count; zero disables ELB creation wait."
  default     = 0
}

variable "wait_for_capacity_timeout" {
  type        = string
  description = "Maximum Terraform capacity wait."
  default     = "20m"
}

variable "scaling_policies" {
  type        = map(object({ adjustment = number, threshold = number, comparison = string, period = optional(number, 60), evaluation_periods = number, cooldown = optional(number, 300) }))
  description = "Optional ASG-average CPU alarm policies; all evaluation periods must breach."
  default     = {}
  validation {
    condition     = alltrue([for p in var.scaling_policies : p.adjustment != 0 && p.threshold >= 0 && p.threshold <= 100 && p.period >= 60 && p.period % 60 == 0 && p.evaluation_periods >= 1 && contains(["GreaterThanThreshold", "LessThanThreshold"], p.comparison)])
    error_message = "Use valid CPU thresholds, period counts and signed scaling adjustments."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources created by this module."
  default     = {}
}
