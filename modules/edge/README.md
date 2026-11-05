# edge module

## Inputs

| Name | Type | Purpose |
|---|---|---|
| `name` | `string` | ALB name and resource prefix; at most 32 characters. |
| `vpc_id` | `string` | Target group VPC. |
| `public_subnet_ids` | `list(string)` | Public subnets across two AZs. |
| `alb_security_group_id` | `string` | ALB security group. |
| `origin_domain_name` | `string` | Owned DNS hostname for the HTTPS origin. |
| `hosted_zone_id` | `string` | Existing public Route 53 zone ID, or null for external DNS. |
| `deletion_protection` | `bool` | Protect ALB from deletion. |
| `setup_mode` | `bool` | Default true; temporary Basic Auth protects initial installation. |

## Outputs

| Name | Purpose |
|---|---|
| `target_group_arn` | Target group consumed by web fleet. |
| `site_url` | Public HTTPS address. |
| `origin_dns_records` | Origin CNAME for external DNS; Route 53 uses an alias instead. |
| `certificate_validation_records` | ACM DNS validation records. |
| `setup_password` | Sensitive temporary password for username `setup`; null when setup mode is disabled. |
