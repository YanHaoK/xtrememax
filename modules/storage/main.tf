resource "aws_efs_file_system" "this" {
  encrypted        = true
  throughput_mode  = "elastic"
  performance_mode = "generalPurpose"
  tags             = { Name = var.name }
}
resource "aws_efs_mount_target" "this" {
  for_each        = { for index, subnet in var.subnet_ids : tostring(index) => subnet }
  file_system_id  = aws_efs_file_system.this.id
  subnet_id       = each.value
  security_groups = [var.security_group_id]
}
resource "aws_efs_access_point" "uploads" {
  file_system_id = aws_efs_file_system.this.id
  posix_user {
    uid = 33
    gid = 33
  }
  root_directory {
    path = "/wordpress/uploads"
    creation_info {
      owner_uid   = 33
      owner_gid   = 33
      permissions = "0755"
    }
  }
  tags = { Name = "${var.name}-uploads" }
}
resource "aws_efs_file_system_policy" "tls" {
  file_system_id = aws_efs_file_system.this.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "DenyUnencryptedTransport"
      Effect    = "Deny"
      Principal = "*"
      Action    = "elasticfilesystem:*"
      Resource  = aws_efs_file_system.this.arn
      Condition = { Bool = { "aws:SecureTransport" = "false" } }
    }]
  })
}
resource "aws_efs_backup_policy" "this" {
  file_system_id = aws_efs_file_system.this.id
  backup_policy { status = "ENABLED" }
}
