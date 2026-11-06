variable "name" {
  type        = string
  description = "Security group name prefix."
}

variable "vpc_id" {
  type        = string
  description = "VPC containing the group."
}

variable "description" {
  type        = string
  description = "Purpose of the security boundary."
  default     = "Managed security group"
}

variable "ingress_rules" {
  type        = map(object({ description = optional(string), ip_protocol = optional(string, "tcp"), from_port = optional(number), to_port = optional(number), cidr_ipv4 = optional(string), cidr_ipv6 = optional(string), referenced_security_group_id = optional(string), prefix_list_id = optional(string) }))
  description = "Explicit ingress rules; empty means deny."
  default     = {}
  validation {
    condition     = alltrue([for r in var.ingress_rules : length(compact([r.cidr_ipv4, r.cidr_ipv6, r.referenced_security_group_id, r.prefix_list_id])) == 1])
    error_message = "Each rule must select exactly one CIDR, group or prefix-list source/destination."
  }
}

variable "egress_rules" {
  type        = map(object({ description = optional(string), ip_protocol = optional(string, "tcp"), from_port = optional(number), to_port = optional(number), cidr_ipv4 = optional(string), cidr_ipv6 = optional(string), referenced_security_group_id = optional(string), prefix_list_id = optional(string) }))
  description = "Explicit egress rules; empty means deny."
  default     = {}
  validation {
    condition     = alltrue([for r in var.egress_rules : length(compact([r.cidr_ipv4, r.cidr_ipv6, r.referenced_security_group_id, r.prefix_list_id])) == 1])
    error_message = "Each rule must select exactly one CIDR, group or prefix-list source/destination."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources created by this module."
  default     = {}
}
