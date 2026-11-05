mock_provider "aws" {}
mock_provider "random" {}
variables {
  name                  = "test-school"
  vpc_id                = "vpc-0123456789abcdef0"
  public_subnet_ids     = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  alb_security_group_id = "sg-0123456789abcdef0"
  origin_domain_name    = "origin.school.example.org"
  hosted_zone_id        = null
  deletion_protection   = true
}
run "encrypted_uncached_dynamic_traffic" {
  command = plan
  assert {
    condition     = aws_lb_listener.https.protocol == "HTTPS" && aws_lb_listener.https.port == 443 && aws_lb_listener.https.default_action[0].type == "fixed-response"
    error_message = "ALB must use HTTPS and reject requests without the origin header."
  }
  assert {
    condition     = one(one(aws_cloudfront_distribution.this.origin).custom_origin_config).origin_protocol_policy == "https-only"
    error_message = "CloudFront-to-ALB must require HTTPS."
  }
  assert {
    condition     = aws_cloudfront_distribution.this.default_cache_behavior[0].viewer_protocol_policy == "redirect-to-https" && aws_cloudfront_distribution.this.ordered_cache_behavior[0].path_pattern == "/wp-content/uploads/*"
    error_message = "Redirect viewers to HTTPS and limit static caching to public uploads."
  }
}
