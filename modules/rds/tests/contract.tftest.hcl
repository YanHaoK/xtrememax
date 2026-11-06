mock_provider "aws" {}
mock_provider "random" {}
variables {
  name               = "example-database"
  engine             = "postgres"
  engine_version     = "17"
  instance_class     = "db.t4g.micro"
  database_name      = "inventory"
  master_username    = "platform_owner"
  subnet_ids         = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  security_group_ids = ["sg-0123456789abcdef0"]
  parameter_group    = { family = "postgres17", parameters = { "rds.force_ssl" = { value = "1" } } }
}
run "capability_contract" {
  command = plan
  assert {
    condition     = aws_db_instance.this.engine == "postgres" && aws_db_instance.this.db_name == "inventory" && aws_db_instance.this.username == "platform_owner"
    error_message = "RDS must support a different engine and caller-owned schema/identity."
  }
  assert {
    condition     = !aws_db_instance.this.publicly_accessible && aws_db_instance.this.storage_encrypted && aws_db_instance.this.manage_master_user_password && aws_db_instance.this.multi_az
    error_message = "Private encrypted RDS with managed credentials and standby must remain the default."
  }
  assert {
    condition     = aws_db_instance.this.backup_retention_period == 7 && !aws_db_instance.this.skip_final_snapshot
    error_message = "Recovery protections must remain enabled."
  }
}
