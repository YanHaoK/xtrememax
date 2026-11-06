variable "name" {
  type        = string
  description = "Resource name prefix."
}

variable "mount_targets" {
  type        = map(string)
  description = "One subnet ID per AZ, keyed by a stable caller identifier."
}

variable "security_group_ids" {
  type        = list(string)
  description = "Mount-target security group IDs."
}

variable "kms_key_id" {
  type        = string
  description = "Optional customer-managed encryption key."
  default     = null
}

variable "access_points" {
  type        = map(object({ path = string, uid = number, gid = number, permissions = optional(string, "0755") }))
  description = "Caller-specific directory and POSIX identities."
  default     = {}
  validation {
    condition     = alltrue([for ap in var.access_points : startswith(ap.path, "/") && ap.uid >= 0 && ap.gid >= 0 && can(regex("^[0-7]{3,4}$", ap.permissions))])
    error_message = "Use absolute access-point paths, valid IDs and octal permissions."
  }
}

variable "backup_enabled" {
  type        = bool
  description = "Enable automatic filesystem backups."
  default     = true
}

variable "policy_json" {
  type        = string
  description = "Optional complete filesystem policy; default denies non-TLS access."
  default     = null
  validation {
    condition     = var.policy_json == null || can(jsondecode(var.policy_json))
    error_message = "Filesystem policy must be valid JSON."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources created by this module."
  default     = {}
}
