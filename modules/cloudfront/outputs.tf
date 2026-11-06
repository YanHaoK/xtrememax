output "domain_name" {
  description = "Public distribution hostname."
  value       = aws_cloudfront_distribution.this.domain_name
}

output "distribution_id" {
  description = "Distribution ID."
  value       = aws_cloudfront_distribution.this.id
}

output "site_url" {
  description = "Default HTTPS URL."
  value       = "https://${aws_cloudfront_distribution.this.domain_name}"
}
