output "endpoint" {
  description = "Private instance hostname."
  value       = aws_db_instance.this.address
}

output "resource_id" {
  description = "Stable RDS resource identifier."
  value       = aws_db_instance.this.resource_id
}

output "master_secret_arn" {
  description = "RDS-managed administrator secret ARN, not its value."
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}
