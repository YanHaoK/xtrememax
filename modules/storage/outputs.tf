output "file_system_id" {
  description = "EFS filesystem ID."
  value       = aws_efs_file_system.this.id
}

output "file_system_arn" {
  description = "EFS ARN for scoped IAM."
  value       = aws_efs_file_system.this.arn
}

output "access_point_id" {
  description = "Uploads access point ID."
  value       = aws_efs_access_point.uploads.id
}

output "access_point_arn" {
  description = "Uploads access point ARN for IAM conditions."
  value       = aws_efs_access_point.uploads.arn
}
