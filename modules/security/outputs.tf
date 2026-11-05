output "alb_security_group_id" {
  description = "Security group for alb."
  value       = aws_security_group.alb.id
}

output "web_security_group_id" {
  description = "Security group for web."
  value       = aws_security_group.web.id
}

output "db_security_group_id" {
  description = "Security group for db."
  value       = aws_security_group.db.id
}

output "efs_security_group_id" {
  description = "Security group for efs."
  value       = aws_security_group.efs.id
}

output "bootstrap_security_group_id" {
  description = "Security group for bootstrap."
  value       = aws_security_group.bootstrap.id
}
