resource "aws_db_subnet_group" "this" {
  name       = var.name
  subnet_ids = var.data_subnet_ids
}
resource "aws_db_parameter_group" "this" {
  name_prefix = "${var.name}-"
  family      = "mysql8.4"
  parameter {
    name  = "require_secure_transport"
    value = "1"
  }
  lifecycle { create_before_destroy = true }
}
resource "aws_db_instance" "this" {
  identifier                      = var.name
  engine                          = "mysql"
  engine_version                  = "8.4"
  auto_minor_version_upgrade      = true
  instance_class                  = var.instance_class
  allocated_storage               = 20
  max_allocated_storage           = 100
  storage_type                    = "gp3"
  storage_encrypted               = true
  db_name                         = "wordpress"
  username                        = "dbadmin"
  manage_master_user_password     = true
  db_subnet_group_name            = aws_db_subnet_group.this.name
  vpc_security_group_ids          = [var.db_security_group_id]
  parameter_group_name            = aws_db_parameter_group.this.name
  publicly_accessible             = false
  multi_az                        = var.multi_az
  backup_retention_period         = 7
  backup_window                   = "18:00-19:00"
  maintenance_window              = "sun:19:00-sun:20:00"
  enabled_cloudwatch_logs_exports = ["error", "slowquery"]
  deletion_protection             = var.deletion_protection
  skip_final_snapshot             = false
  final_snapshot_identifier       = "${var.name}-final-${random_id.snapshot.hex}"
  copy_tags_to_snapshot           = true
  apply_immediately               = false
}
resource "random_id" "snapshot" { byte_length = 4 }
resource "aws_secretsmanager_secret" "app" {
  name_prefix             = "${var.name}/wordpress-"
  description             = "Schema-scoped WordPress credentials and shared salts; value written by initializer, never Terraform"
  recovery_window_in_days = 7
}
resource "aws_cloudwatch_log_group" "bootstrap" {
  name              = "/aws/lambda/${var.name}-db-init"
  retention_in_days = 30
}
resource "aws_iam_role" "bootstrap" {
  name_prefix = "${var.name}-db-init-"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "lambda.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}
resource "aws_iam_role_policy" "bootstrap" {
  role = aws_iam_role.bootstrap.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = ["secretsmanager:GetSecretValue"], Resource = [aws_db_instance.this.master_user_secret[0].secret_arn, aws_secretsmanager_secret.app.arn] },
      { Effect = "Allow", Action = ["secretsmanager:PutSecretValue"], Resource = aws_secretsmanager_secret.app.arn },
      { Effect = "Allow", Action = ["logs:CreateLogStream", "logs:PutLogEvents"], Resource = "${aws_cloudwatch_log_group.bootstrap.arn}:*" },
      # Lambda ENI API operations do not all support resource-level permissions.
      { Effect = "Allow", Action = ["ec2:CreateNetworkInterface", "ec2:DescribeNetworkInterfaces", "ec2:DescribeSubnets", "ec2:DeleteNetworkInterface", "ec2:AssignPrivateIpAddresses", "ec2:UnassignPrivateIpAddresses"], Resource = "*" }
    ]
  })
}
resource "aws_lambda_function" "bootstrap" {
  function_name                  = "${var.name}-db-init"
  role                           = aws_iam_role.bootstrap.arn
  filename                       = var.bootstrap_zip_path
  source_code_hash               = filebase64sha256(var.bootstrap_zip_path)
  handler                        = "handler.handler"
  runtime                        = "python3.12"
  timeout                        = 120
  memory_size                    = 128
  reserved_concurrent_executions = 1
  vpc_config {
    subnet_ids         = var.app_subnet_ids
    security_group_ids = [var.bootstrap_security_group_id]
  }
  environment {
    variables = {
      MASTER_SECRET_ARN = aws_db_instance.this.master_user_secret[0].secret_arn
      APP_SECRET_ARN    = aws_secretsmanager_secret.app.arn
      DB_HOST           = aws_db_instance.this.address
    }
  }
  depends_on = [aws_iam_role_policy.bootstrap]
}
resource "aws_lambda_invocation" "bootstrap" {
  function_name = aws_lambda_function.bootstrap.function_name
  input         = jsonencode({ operation = "ensure_wordpress_user" })
  triggers = {
    code   = aws_lambda_function.bootstrap.source_code_hash
    db     = aws_db_instance.this.resource_id
    secret = aws_secretsmanager_secret.app.arn
  }
  lifecycle {
    postcondition {
      condition     = try(jsondecode(self.result).status == "ready", false)
      error_message = "Database initializer did not return ready. Inspect its CloudWatch log before continuing."
    }
  }
}
