output "file_system_id" {
  description = "Filesystem ID."
  value       = aws_efs_file_system.this.id
}

output "file_system_arn" {
  description = "Filesystem ARN."
  value       = aws_efs_file_system.this.arn
}

output "access_point_ids" {
  description = "Access point IDs by caller key."
  value       = { for key, ap in aws_efs_access_point.this : key => ap.id }
}

output "access_point_arns" {
  description = "Access point ARNs by caller key."
  value       = { for key, ap in aws_efs_access_point.this : key => ap.arn }
}
