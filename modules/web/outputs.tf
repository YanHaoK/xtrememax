output "asg_name" {
  description = "Auto Scaling group identifier."
  value       = aws_autoscaling_group.web.name
}

output "role_arn" {
  description = "Instance role ARN for audit."
  value       = aws_iam_role.web.arn
}
