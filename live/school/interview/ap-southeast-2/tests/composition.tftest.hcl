mock_provider "aws" {}
mock_provider "random" {}
variables {
  aws_account_id     = "123456789012"
  origin_domain_name = "origin.school.example.org"
  ami_id             = "ami-0123456789abcdef0"
  wordpress_image    = "wordpress@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
}
run "complete_root_plan_with_mocks" {
  command = plan
}
run "reject_unpinned_image" {
  command = plan
  variables { wordpress_image = "wordpress:latest" }
  expect_failures = [var.wordpress_image]
}
run "reject_capacity_outside_requirement" {
  command = plan
  variables { desired_capacity = 5 }
  expect_failures = [var.desired_capacity]
}
run "reject_invalid_account_id" {
  command = plan
  variables { aws_account_id = "not-an-account" }
  expect_failures = [var.aws_account_id]
}
