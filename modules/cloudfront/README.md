# cloudfront

A CDN for one HTTPS custom origin with caller-owned cache/forwarding policies, optional ordered paths, verification headers and function associations. The default public address uses the distribution certificate; custom aliases require an ACM certificate in us-east-1.

## Inputs

| Name | Type | Default | Purpose |
|---|---|---|---|
| `name` | `string` | `required` | Distribution description. |
| `origin` | `object({ id = string, domain_name = string, custom_headers = optional(map(string), {}) })` | `required` | HTTPS custom origin and optional caller-owned verification headers. |
| `default_behavior` | `object({ cache_policy_id = string, origin_request_policy_id = optional(string), response_headers_policy_id = optional(string), viewer_protocol_policy = optional(string, "redirect-to-https"), allowed_methods = optional(list(string), ["GET", "HEAD", "OPTIONS"]), functions = optional(map(string), {}) })` | `required` | Default caching, forwarding and function associations. |
| `ordered_behaviors` | `list(object({ path_pattern = string, cache_policy_id = string, origin_request_policy_id = optional(string), response_headers_policy_id = optional(string), viewer_protocol_policy = optional(string, "redirect-to-https"), allowed_methods = optional(list(string), ["GET", "HEAD", "OPTIONS"]), functions = optional(map(string), {}) }))` | `[]` | Additional cache behaviors, in caller-defined precedence order. |
| `price_class` | `string` | `"PriceClass_100"` | Geographic price class. |
| `aliases` | `list(string)` | `[]` | Optional viewer hostnames; requires an issued us-east-1 certificate. |
| `viewer_certificate_arn` | `string` | `null` | Optional issued ACM certificate in us-east-1; null uses the default distribution hostname. |
| `tags` | `map(string)` | `{}` | Tags applied to resources created by this module. |

## Outputs

| Name | Purpose |
|---|---|
| `domain_name` | Public distribution hostname. |
| `distribution_id` | Distribution ID. |
| `site_url` | Default HTTPS URL. |

## Example

Illustrative inputs using fixture identifiers. From a consumer under `examples/`, replace existing-resource IDs before any real deployment.

```hcl
module "example" {
  source = "../../modules/cloudfront"
name             = "example-cdn"
  origin           = { id = "api", domain_name = "origin.example.net" }
  default_behavior = { cache_policy_id = "413f160f-1b70-4c8b-8da5-f9c7a4b5a123" }
}
```

## Boundaries

The module configures no AWS provider or backend. Pass `tags` explicitly when the consumer does not use provider default tags. Each consumer owns its lockfile; module requirements declare compatibility. See `tests/` for a credential-free contract plan.
