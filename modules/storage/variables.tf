variable "name" {
  description = "Resource name prefix."
  type        = string
}

variable "subnet_ids" {
  description = "One data subnet per AZ."
  type        = list(string)
}

variable "security_group_id" {
  description = "EFS security group accepting NFS only from web instances."
  type        = string
}
