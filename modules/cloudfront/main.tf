resource "aws_cloudfront_distribution" "this" {
  enabled         = true
  is_ipv6_enabled = true
  comment         = var.name
  price_class     = var.price_class
  http_version    = "http2and3"
  aliases         = var.aliases
  tags            = var.tags
  origin {
    domain_name = var.origin.domain_name
    origin_id   = var.origin.id
    dynamic "custom_header" {
      for_each = var.origin.custom_headers
      content {
        name  = custom_header.key
        value = custom_header.value
      }
    }
    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "https-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }
  default_cache_behavior {
    target_origin_id           = var.origin.id
    viewer_protocol_policy     = var.default_behavior.viewer_protocol_policy
    allowed_methods            = var.default_behavior.allowed_methods
    cached_methods             = ["GET", "HEAD"]
    cache_policy_id            = var.default_behavior.cache_policy_id
    origin_request_policy_id   = var.default_behavior.origin_request_policy_id
    response_headers_policy_id = var.default_behavior.response_headers_policy_id
    compress                   = true
    dynamic "function_association" {
      for_each = var.default_behavior.functions
      content {
        event_type   = function_association.key
        function_arn = function_association.value
      }
    }
  }
  dynamic "ordered_cache_behavior" {
    for_each = var.ordered_behaviors
    content {
      path_pattern               = ordered_cache_behavior.value.path_pattern
      target_origin_id           = var.origin.id
      viewer_protocol_policy     = ordered_cache_behavior.value.viewer_protocol_policy
      allowed_methods            = ordered_cache_behavior.value.allowed_methods
      cached_methods             = ["GET", "HEAD"]
      cache_policy_id            = ordered_cache_behavior.value.cache_policy_id
      origin_request_policy_id   = ordered_cache_behavior.value.origin_request_policy_id
      response_headers_policy_id = ordered_cache_behavior.value.response_headers_policy_id
      compress                   = true
      dynamic "function_association" {
        for_each = ordered_cache_behavior.value.functions
        content {
          event_type   = function_association.key
          function_arn = function_association.value
        }
      }
    }
  }
  restrictions {
    geo_restriction { restriction_type = "none" }
  }
  viewer_certificate {
    cloudfront_default_certificate = var.viewer_certificate_arn == null
    acm_certificate_arn            = var.viewer_certificate_arn
    ssl_support_method             = var.viewer_certificate_arn == null ? null : "sni-only"
    minimum_protocol_version       = var.viewer_certificate_arn == null ? "TLSv1" : "TLSv1.2_2021"
  }
}
