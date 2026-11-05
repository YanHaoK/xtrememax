output "target_group_arn" {
  description = "Target group consumed by web fleet."
  value       = aws_lb_target_group.web.arn
}

output "site_url" {
  description = "Public HTTPS address."
  value       = "https://${aws_cloudfront_distribution.this.domain_name}"
}
output "setup_password" {
  description = "Temporary password for username setup; null after setup mode is disabled."
  value       = var.setup_mode ? random_password.setup.result : null
  sensitive   = true
}

output "origin_dns_records" {
  description = "Origin CNAME for external DNS; Route 53 uses an alias instead."
  value       = { name = var.origin_domain_name, type = "CNAME", value = aws_lb.this.dns_name }
}

output "certificate_validation_records" {
  description = "ACM DNS validation records."
  value       = aws_acm_certificate.origin.domain_validation_options
}
