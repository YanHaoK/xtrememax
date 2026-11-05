mock_provider "aws" {}
mock_provider "random" {}
variables {
  name                        = "test-school"
  region                      = "ap-southeast-1"
  data_subnet_ids             = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  app_subnet_ids              = ["subnet-0123456789abcdef2", "subnet-0123456789abcdef3"]
  db_security_group_id        = "sg-0123456789abcdef0"
  bootstrap_security_group_id = "sg-0123456789abcdef1"
  instance_class              = "db.t4g.micro"
  multi_az                    = true
  deletion_protection         = true
  bootstrap_zip_path          = "../../build/db-bootstrap.zip"
}
run "private_encrypted_database" {
  command = plan
  assert {
    condition     = !aws_db_instance.this.publicly_accessible && aws_db_instance.this.storage_encrypted && aws_db_instance.this.multi_az
    error_message = "Database must be private, encrypted and Multi-AZ."
  }
  assert {
    condition     = aws_db_instance.this.manage_master_user_password && aws_db_instance.this.backup_retention_period >= 7 && !aws_db_instance.this.skip_final_snapshot
    error_message = "Use managed master credentials and retain recovery options."
  }
  assert {
    condition     = one(aws_db_parameter_group.this.parameter).name == "require_secure_transport" && one(aws_db_parameter_group.this.parameter).value == "1"
    error_message = "MySQL must reject plaintext connections."
  }
}
