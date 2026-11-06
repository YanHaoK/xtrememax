resource "aws_db_subnet_group" "this" {
  name       = var.name
  subnet_ids = var.subnet_ids
  tags       = var.tags
}
resource "aws_db_parameter_group" "this" {
  count       = var.parameter_group == null ? 0 : 1
  name_prefix = "${var.name}-"
  family      = var.parameter_group.family
  dynamic "parameter" {
    for_each = var.parameter_group.parameters
    content {
      name         = parameter.key
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }
  tags = var.tags
  lifecycle { create_before_destroy = true }
}
resource "aws_db_instance" "this" {
  identifier                      = var.name
  engine                          = var.engine
  engine_version                  = var.engine_version
  auto_minor_version_upgrade      = true
  instance_class                  = var.instance_class
  allocated_storage               = var.storage.allocated
  max_allocated_storage           = var.storage.maximum
  storage_type                    = var.storage.type
  storage_encrypted               = true
  kms_key_id                      = var.storage.kms_key_id
  db_name                         = var.database_name
  username                        = var.master_username
  manage_master_user_password     = true
  db_subnet_group_name            = aws_db_subnet_group.this.name
  vpc_security_group_ids          = var.security_group_ids
  parameter_group_name            = var.parameter_group == null ? null : aws_db_parameter_group.this[0].name
  publicly_accessible             = false
  multi_az                        = var.multi_az
  backup_retention_period         = var.backup_retention_days
  backup_window                   = "18:00-19:00"
  maintenance_window              = "sun:19:00-sun:20:00"
  enabled_cloudwatch_logs_exports = var.log_exports
  deletion_protection             = var.deletion_protection
  skip_final_snapshot             = false
  final_snapshot_identifier       = "${var.name}-final-${random_id.snapshot.hex}"
  copy_tags_to_snapshot           = true
  tags                            = var.tags
  apply_immediately               = false
}
resource "random_id" "snapshot" { byte_length = 4 }
