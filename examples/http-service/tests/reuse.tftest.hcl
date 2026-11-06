mock_provider "aws" {}
variables {
  ami_id               = "ami-0123456789abcdef0"
  vpc_id               = "vpc-0123456789abcdef0"
  subnet_ids           = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  alb_subnet_ids       = ["subnet-0123456789abcdef2", "subnet-0123456789abcdef3"]
  instance_profile_arn = "arn:aws:iam::123456789012:instance-profile/example"
  certificate_arn      = "arn:aws:acm:ap-southeast-2:123456789012:certificate/01234567-89ab-cdef-0123-456789abcdef"
  client_cidr          = "192.0.2.0/24"
}
run "different_application_same_modules" {
  command = plan
  assert {
    condition     = module.fleet.capacity.maximum == 3 && module.fleet.cpu_alarms["grow"].threshold == 65 && module.fleet.cpu_alarms["grow"].evaluation_periods == 5
    error_message = "The example must use its own fleet and scaling choices."
  }
}
