module "database" {
  source              = "../modules/rds"
  name                = local.prefix
  engine              = "mysql"
  engine_version      = "8.4"
  database_name       = "wordpress"
  master_username     = "dbadmin"
  instance_class      = var.db_instance_class
  subnet_ids          = local.data_subnet_ids
  security_group_ids  = [module.security_groups["db"].id]
  multi_az            = var.db_multi_az
  deletion_protection = var.deletion_protection
  parameter_group     = { family = "mysql8.4", parameters = { require_secure_transport = { value = "1" } } }
  log_exports         = ["error", "slowquery"]
  tags                = local.tags
}

resource "aws_secretsmanager_secret" "app" {
  name_prefix             = "${local.prefix}/wordpress-"
  description             = "Schema-scoped WordPress credentials and shared salts; value written by initializer, never Terraform"
  recovery_window_in_days = 7
}
resource "aws_cloudwatch_log_group" "bootstrap" {
  name              = "/aws/lambda/${local.prefix}-db-init"
  retention_in_days = 30
}
resource "aws_lambda_function" "bootstrap" {
  function_name                  = "${local.prefix}-db-init"
  role                           = aws_iam_role.bootstrap.arn
  filename                       = var.bootstrap_zip_path
  source_code_hash               = filebase64sha256(var.bootstrap_zip_path)
  handler                        = "handler.handler"
  runtime                        = "python3.12"
  timeout                        = 120
  memory_size                    = 128
  reserved_concurrent_executions = 1
  vpc_config {
    subnet_ids         = local.app_subnet_ids
    security_group_ids = [module.security_groups["bootstrap"].id]
  }
  environment {
    variables = {
      MASTER_SECRET_ARN = module.database.master_secret_arn
      APP_SECRET_ARN    = aws_secretsmanager_secret.app.arn
      DB_HOST           = module.database.endpoint
    }
  }
  depends_on = [aws_iam_role_policy.bootstrap, module.network]
}
resource "aws_lambda_invocation" "bootstrap" {
  depends_on    = [aws_vpc_security_group_ingress_rule.mysql, aws_vpc_security_group_egress_rule.mysql, aws_vpc_security_group_egress_rule.https]
  function_name = aws_lambda_function.bootstrap.function_name
  input         = jsonencode({ operation = "ensure_wordpress_user" })
  triggers = {
    code   = aws_lambda_function.bootstrap.source_code_hash
    db     = module.database.resource_id
    secret = aws_secretsmanager_secret.app.arn
  }
  lifecycle {
    postcondition {
      condition     = try(jsondecode(self.result).status == "ready", false)
      error_message = "Database initializer did not return ready. Inspect its CloudWatch log before continuing."
    }
  }
}
