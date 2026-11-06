mock_provider "aws" {}
override_resource {
  target          = aws_efs_file_system.this
  override_during = plan
  values = {
    arn = "arn:aws:elasticfilesystem:ap-southeast-2:123456789012:file-system/fs-0123456789abcdef0"
  }
}
variables {
  name               = "example-files"
  mount_targets      = { a = "subnet-0123456789abcdef0", b = "subnet-0123456789abcdef1" }
  security_group_ids = ["sg-0123456789abcdef0"]
  access_points      = { data = { path = "/service-data", uid = 1001, gid = 1001, permissions = "0750" } }
}
run "capability_contract" {
  command = plan
  assert {
    condition     = aws_efs_file_system.this.encrypted && length(aws_efs_mount_target.this) == 2
    error_message = "Encrypted storage needs caller-selected mount targets."
  }
  assert {
    condition     = aws_efs_access_point.this["data"].posix_user[0].uid == 1001 && aws_efs_access_point.this["data"].root_directory[0].path == "/service-data"
    error_message = "POSIX identity and path must be caller-owned."
  }
  assert {
    condition     = jsondecode(aws_efs_file_system_policy.this.policy).Statement[0].Condition.Bool["aws:SecureTransport"] == "false"
    error_message = "Default filesystem policy must deny non-TLS access."
  }
}
