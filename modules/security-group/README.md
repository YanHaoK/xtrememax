# security-group

One security boundary with optional ingress/egress maps. Each rule selects exactly one IPv4/IPv6 CIDR, referenced group or managed prefix list. Empty rules mean deny.

## Inputs

| Name | Type | Default | Purpose |
|---|---|---|---|
| `name` | `string` | `required` | Security group name prefix. |
| `vpc_id` | `string` | `required` | VPC containing the group. |
| `description` | `string` | `"Managed security group"` | Purpose of the security boundary. |
| `ingress_rules` | `map(object({ description = optional(string), ip_protocol = optional(string, "tcp"), from_port = optional(number), to_port = optional(number), cidr_ipv4 = optional(string), cidr_ipv6 = optional(string), referenced_security_group_id = optional(string), prefix_list_id = optional(string) }))` | `{}` | Explicit ingress rules; empty means deny. |
| `egress_rules` | `map(object({ description = optional(string), ip_protocol = optional(string, "tcp"), from_port = optional(number), to_port = optional(number), cidr_ipv4 = optional(string), cidr_ipv6 = optional(string), referenced_security_group_id = optional(string), prefix_list_id = optional(string) }))` | `{}` | Explicit egress rules; empty means deny. |
| `tags` | `map(string)` | `{}` | Tags applied to resources created by this module. |

## Outputs

| Name | Purpose |
|---|---|
| `id` | Security group ID. |
| `arn` | Security group ARN. |

## Example

Illustrative inputs using fixture identifiers. From a consumer under `examples/`, replace existing-resource IDs before any real deployment.

```hcl
module "example" {
  source = "../../modules/security-group"
name          = "example-service"
  vpc_id        = "vpc-0123456789abcdef0"
  ingress_rules = { api = { from_port = 8080, to_port = 8080, cidr_ipv4 = "10.80.0.0/16" } }
  egress_rules  = { tls = { from_port = 443, to_port = 443, prefix_list_id = "pl-0123456789abcdef0" } }
}
```

## Boundaries

The module configures no AWS provider or backend. Pass `tags` explicitly when the consumer does not use provider default tags. Each consumer owns its lockfile; module requirements declare compatibility. See `tests/` for a credential-free contract plan.
