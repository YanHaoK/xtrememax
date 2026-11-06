mock_provider "aws" {}
variables {
  name             = "example-cdn"
  origin           = { id = "api", domain_name = "origin.example.net" }
  default_behavior = { cache_policy_id = "413f160f-1b70-4c8b-8da5-f9c7a4b5a123" }
}
run "capability_contract" {
  command = plan
  assert {
    condition     = one(one(aws_cloudfront_distribution.this.origin).custom_origin_config).origin_protocol_policy == "https-only"
    error_message = "Origin connection must stay encrypted."
  }
  assert {
    condition     = length(aws_cloudfront_distribution.this.ordered_cache_behavior) == 0 && aws_cloudfront_distribution.this.default_cache_behavior[0].viewer_protocol_policy == "redirect-to-https"
    error_message = "Additional paths and request behavior must be caller-owned."
  }
}
