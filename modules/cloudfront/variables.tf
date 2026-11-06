variable "name" {
  type        = string
  description = "Distribution description."
}

variable "origin" {
  type        = object({ id = string, domain_name = string, custom_headers = optional(map(string), {}) })
  description = "HTTPS custom origin and optional caller-owned verification headers."
}

variable "default_behavior" {
  type        = object({ cache_policy_id = string, origin_request_policy_id = optional(string), response_headers_policy_id = optional(string), viewer_protocol_policy = optional(string, "redirect-to-https"), allowed_methods = optional(list(string), ["GET", "HEAD", "OPTIONS"]), functions = optional(map(string), {}) })
  description = "Default caching, forwarding and function associations."
}

variable "ordered_behaviors" {
  type        = list(object({ path_pattern = string, cache_policy_id = string, origin_request_policy_id = optional(string), response_headers_policy_id = optional(string), viewer_protocol_policy = optional(string, "redirect-to-https"), allowed_methods = optional(list(string), ["GET", "HEAD", "OPTIONS"]), functions = optional(map(string), {}) }))
  description = "Additional cache behaviors, in caller-defined precedence order."
  default     = []
}

variable "price_class" {
  type        = string
  description = "Geographic price class."
  default     = "PriceClass_100"
  validation {
    condition     = contains(["PriceClass_100", "PriceClass_200", "PriceClass_All"], var.price_class)
    error_message = "Use an AWS CloudFront price class."
  }
}

variable "aliases" {
  type        = list(string)
  description = "Optional viewer hostnames; requires an issued us-east-1 certificate."
  default     = []
}

variable "viewer_certificate_arn" {
  type        = string
  description = "Optional issued ACM certificate in us-east-1; null uses the default distribution hostname."
  default     = null
  validation {
    condition     = length(var.aliases) == 0 || var.viewer_certificate_arn != null
    error_message = "Custom viewer aliases require a certificate."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resources created by this module."
  default     = {}
}
