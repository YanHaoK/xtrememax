mock_provider "aws" {}
variables {
  name              = "test-school"
  subnet_ids        = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  security_group_id = "sg-0123456789abcdef0"
}
run "durable_shared_uploads" {
  command = plan
  assert {
    condition     = aws_efs_file_system.this.encrypted && length(aws_efs_mount_target.this) == 2
    error_message = "Encrypted uploads must have a mount target in each AZ."
  }
  assert {
    condition     = aws_efs_access_point.uploads.posix_user[0].uid == 33 && aws_efs_access_point.uploads.root_directory[0].path == "/wordpress/uploads"
    error_message = "Mount must be limited to uploads under the WordPress service identity."
  }
  assert {
    condition     = aws_efs_backup_policy.this.backup_policy[0].status == "ENABLED"
    error_message = "Shared uploads need backups."
  }
}
