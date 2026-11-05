output "site_url" {
  description = "CloudFront HTTPS URL; finish the WordPress installer only after deployment tests."
  value       = module.edge.site_url
}
output "setup_password" {
  description = "Temporary site setup password, username setup. Only expose locally with terraform output -raw setup_password."
  value       = module.edge.setup_password
  sensitive   = true
}
output "origin_dns_records" {
  description = "External-DNS instructions when hosted_zone_id is null."
  value       = module.edge.origin_dns_records
}
output "certificate_validation_records" {
  description = "Publish these records if DNS is outside Route 53."
  value       = module.edge.certificate_validation_records
}
output "asg_name" {
  description = "Fleet identifier for verification and controlled load tests."
  value       = module.web.asg_name
}
output "database_endpoint" {
  description = "Private database endpoint, no password."
  value       = module.database.endpoint
}
output "vpc_id" {
  description = "VPC created by the network module."
  value       = module.network.vpc_id
}
