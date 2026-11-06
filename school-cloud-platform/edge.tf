resource "random_password" "origin" {
  length  = 48
  special = false
}
resource "random_password" "setup" {
  length  = 32
  special = false
}
resource "aws_cloudfront_function" "setup" {
  name    = "${local.prefix}-setup"
  runtime = "cloudfront-js-2.0"
  publish = true
  comment = "Temporary authentication while WordPress is being installed"
  code    = <<-JS
    function handler(event) {
      var request = event.request;
      var auth = request.headers.authorization;
      if (!auth || auth.value !== "Basic ${base64encode("setup:${random_password.setup.result}")}") {
        return {
          statusCode: 401,
          statusDescription: 'Unauthorized',
          headers: {
            'www-authenticate': { value: 'Basic realm="School setup"' },
            'cache-control': { value: 'no-store' }
          }
        };
      }
      delete request.headers.authorization;
      return request;
    }
  JS
}
resource "aws_acm_certificate" "origin" {
  domain_name       = var.origin_domain_name
  validation_method = "DNS"
  lifecycle { create_before_destroy = true }
}
resource "aws_route53_record" "validation" {
  for_each = var.hosted_zone_id == null ? {} : {
    for record in aws_acm_certificate.origin.domain_validation_options : record.domain_name => record
  }
  zone_id = var.hosted_zone_id
  name    = each.value.resource_record_name
  type    = each.value.resource_record_type
  records = [each.value.resource_record_value]
  ttl     = 60
}
resource "aws_acm_certificate_validation" "origin" {
  certificate_arn         = aws_acm_certificate.origin.arn
  validation_record_fqdns = var.hosted_zone_id == null ? null : [for record in aws_route53_record.validation : record.fqdn]
  timeouts { create = "45m" }
}
resource "aws_route53_record" "origin" {
  count   = var.hosted_zone_id == null ? 0 : 1
  zone_id = var.hosted_zone_id
  name    = var.origin_domain_name
  type    = "A"
  alias {
    name                   = module.alb.dns_name
    zone_id                = module.alb.zone_id
    evaluate_target_health = true
  }
}
resource "aws_lb_listener_rule" "cloudfront" {
  listener_arn = module.alb.listener_arn
  priority     = 100
  condition {
    http_header {
      http_header_name = "X-Origin-Verify"
      values           = [random_password.origin.result]
    }
  }
  action {
    type             = "forward"
    target_group_arn = module.alb.target_group_arn
  }
}
data "aws_cloudfront_cache_policy" "disabled" { name = "Managed-CachingDisabled" }
data "aws_cloudfront_cache_policy" "static" { name = "Managed-CachingOptimized" }
data "aws_cloudfront_origin_request_policy" "dynamic" { name = "Managed-AllViewerExceptHostHeader" }
data "aws_cloudfront_response_headers_policy" "security" { name = "Managed-SecurityHeadersPolicy" }
module "alb" {
  source              = "../modules/alb"
  name                = local.prefix
  vpc_id              = module.network.vpc_id
  subnet_ids          = local.public_subnet_ids
  security_group_ids  = [module.security_groups["alb"].id]
  certificate_arn     = aws_acm_certificate_validation.origin.certificate_arn
  deletion_protection = var.deletion_protection
  target_port         = 80
  target_name_prefix  = "wp-"
  health_check_path   = "/healthz.php"
  tags                = local.tags
}
locals {
  setup_functions = var.setup_mode ? { "viewer-request" = aws_cloudfront_function.setup.arn } : {}
}
module "cdn" {
  source      = "../modules/cloudfront"
  name        = local.prefix
  price_class = "PriceClass_200"
  origin      = { id = "alb", domain_name = var.origin_domain_name, custom_headers = { "X-Origin-Verify" = random_password.origin.result } }
  default_behavior = {
    cache_policy_id            = data.aws_cloudfront_cache_policy.disabled.id
    origin_request_policy_id   = data.aws_cloudfront_origin_request_policy.dynamic.id
    response_headers_policy_id = data.aws_cloudfront_response_headers_policy.security.id
    allowed_methods            = ["GET", "HEAD", "OPTIONS", "PUT", "PATCH", "POST", "DELETE"]
    functions                  = local.setup_functions
  }
  ordered_behaviors = [{
    path_pattern               = "/wp-content/uploads/*"
    cache_policy_id            = data.aws_cloudfront_cache_policy.static.id
    response_headers_policy_id = data.aws_cloudfront_response_headers_policy.security.id
    functions                  = local.setup_functions
  }]
  tags       = local.tags
  depends_on = [aws_lb_listener_rule.cloudfront, aws_route53_record.origin]
}
