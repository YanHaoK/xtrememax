variable "name" {
  description = "Resource name prefix."
  type        = string
}

variable "region" {
  description = "Deployment region."
  type        = string
}

variable "data_subnet_ids" {
  description = "Isolated RDS subnets in two AZs."
  type        = list(string)
}

variable "app_subnet_ids" {
  description = "Private NAT-enabled subnets for the initializer."
  type        = list(string)
}

variable "db_security_group_id" {
  description = "Database security group."
  type        = string
}

variable "bootstrap_security_group_id" {
  description = "Initializer security group."
  type        = string
}

variable "instance_class" {
  description = "RDS MySQL instance class."
  type        = string
}

variable "multi_az" {
  description = "Enable database standby in another AZ."
  type        = bool
}

variable "deletion_protection" {
  description = "Protect database from deletion."
  type        = bool
}

variable "bootstrap_zip_path" {
  description = "Locally prepared Lambda ZIP with PyMySQL and RDS CA bundle."
  type        = string
}
