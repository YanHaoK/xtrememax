output "endpoint" {
  description = "Private DNS address."
  value       = aws_db_instance.this.address
}

output "app_secret_arn" {
  description = "Application secret ARN; output depends on successful initialization."
  value       = aws_secretsmanager_secret.app.arn
  depends_on  = [aws_lambda_invocation.bootstrap]
}
