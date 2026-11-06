variable "name" {
  type        = string
  description = "Database identifier and resource prefix."
}

variable "engine" {
  type        = string
  description = "RDS engine supported by this instance module."
  validation {
    condition     = contains(["mysql", "mariadb", "postgres"], var.engine)
    error_message = "Supported engines: mysql, mariadb, postgres."
  }
}

variable "engine_version" {
  type        = string
  description = "Reviewed engine version; minor prefix may allow managed patch selection."
}

variable "instance_class" {
  type        = string
  description = "RDS instance class."
}

variable "database_name" {
  type        = string
  description = "Optional initial schema/database; null skips initial creation."
  default     = null
}

variable "master_username" {
  type        = string
  description = "Administrator identity, supplied by the caller."
}

variable "subnet_ids" {
  type        = list(string)
  description = "Private subnets across at least two AZs."
}

variable "security_group_ids" {
  type        = list(string)
  description = "Caller-owned database security boundaries."
}

variable "multi_az" {
  type        = bool
  description = "Create a standby in another AZ."
  default     = true
}

variable "backup_retention_days" {
  type        = number
  description = "Automated backup retention."
  default     = 7
  validation {
    condition     = var.backup_retention_days >= 1 && var.backup_retention_days <= 35
    error_message = "Retention must be 1-35 days."
  }
}

variable "deletion_protection" {
  type        = bool
  description = "Protect against accidental deletion."
  default     = true
}

variable "storage" {
  type        = object({ allocated = optional(number, 20), maximum = optional(number, 100), type = optional(string, "gp3"), kms_key_id = optional(string) })
  description = "Encrypted storage settings; null KMS ID uses the AWS-managed key."
  default     = {}
  validation {
    condition     = var.storage.allocated > 0 && var.storage.maximum >= var.storage.allocated
    error_message = "Storage maximum must cover allocated capacity."
  }
}

variable "parameter_group" {
  type        = object({ family = string, parameters = map(object({ value = string, apply_method = optional(string, "immediate") })) })
  description = "Optional engine-specific parameters supplied by the caller."
  default     = null
}

variable "log_exports" {
  type        = list(string)
  description = "Engine-appropriate log streams to export."
  default     = []
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources created by this module."
  default     = {}
}
