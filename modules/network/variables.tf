variable "name" {
  description = "Resource name prefix."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 /16 address space."
  type        = string
}

variable "availability_zones" {
  description = "Two distinct AZ names."
  type        = list(string)
}

variable "single_nat_gateway" {
  description = "Use one NAT for lower cost, sacrificing AZ independence."
  type        = bool
}
