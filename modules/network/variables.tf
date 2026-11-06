variable "name" {
  type        = string
  description = "Resource name prefix."
}

variable "vpc_cidr" {
  type        = string
  description = "IPv4 VPC address range."
  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "Use a valid IPv4 CIDR."
  }
}

variable "create_internet_gateway" {
  type        = bool
  description = "Attach an internet gateway; disable for a completely isolated VPC."
  default     = true
}

variable "subnets" {
  type        = map(object({ cidr = string, availability_zone = string, tier = string, route_table_key = string, assign_public_ip = optional(bool, false) }))
  description = "Named subnets; tier is an organizational label, not a hardcoded topology."
  validation {
    condition     = length(var.subnets) > 0 && alltrue([for s in var.subnets : can(cidrnetmask(s.cidr))])
    error_message = "Provide valid subnet CIDRs and existing route-table keys."
  }
}

variable "route_tables" {
  type        = map(object({ internet_gateway = optional(bool, false), nat_gateway_key = optional(string) }))
  description = "Default IPv4 route per table; neither target means isolated."
  default     = {}
  validation {
    condition     = alltrue([for r in var.route_tables : !(r.internet_gateway && r.nat_gateway_key != null) && (!r.internet_gateway || var.create_internet_gateway) && (r.nat_gateway_key == null || contains(keys(var.nat_gateways), r.nat_gateway_key))])
    error_message = "Use at most one valid default-route target."
  }
}

variable "nat_gateways" {
  type        = map(object({ subnet_key = string }))
  description = "Optional NAT gateways keyed independently from subnet names."
  default     = {}
  validation {
    condition     = alltrue([for n in var.nat_gateways : contains(keys(var.subnets), n.subnet_key)]) && (length(var.nat_gateways) == 0 || var.create_internet_gateway)
    error_message = "NAT needs an existing public subnet and internet gateway."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources created by this module."
  default     = {}
}
