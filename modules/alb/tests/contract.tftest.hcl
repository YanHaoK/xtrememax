mock_provider "aws" {}
variables {
  name               = "example-api"
  vpc_id             = "vpc-0123456789abcdef0"
  subnet_ids         = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  security_group_ids = ["sg-0123456789abcdef0"]
  certificate_arn    = "arn:aws:acm:ap-southeast-2:123456789012:certificate/01234567-89ab-cdef-0123-456789abcdef"
  target_port        = 8080
  health_check_path  = "/ready"
}
run "capability_contract" {
  command = plan
  assert {
    condition     = aws_lb_target_group.this.port == 8080 && aws_lb_target_group.this.health_check[0].path == "/ready"
    error_message = "Port and health endpoint must come from the application."
  }
  assert {
    condition     = aws_lb_listener.https.protocol == "HTTPS" && aws_lb_listener.https.default_action[0].type == "fixed-response"
    error_message = "HTTPS and default rejection must remain secure defaults."
  }
}
