# alb

An application load balancer, target group and HTTPS listener with a rejecting default action. The caller supplies an issued certificate, health path, target port/protocol and forwarding rules. Internal load balancers are supported.

## Inputs

| Name | Type | Default | Purpose |
|---|---|---|---|
| `name` | `string` | `required` | Load balancer identifier (maximum 32 characters). |
| `vpc_id` | `string` | `required` | VPC for targets. |
| `subnet_ids` | `list(string)` | `required` | At least two load-balancer subnets. |
| `security_group_ids` | `list(string)` | `required` | Load-balancer security group IDs. |
| `internal` | `bool` | `false` | Use an internal rather than internet-facing ALB. |
| `certificate_arn` | `string` | `required` | Issued regional ACM certificate for the HTTPS listener. |
| `deletion_protection` | `bool` | `true` | Protect ALB from deletion. |
| `target_port` | `number` | `required` | Application target port. |
| `target_protocol` | `string` | `"HTTP"` | Application target protocol. |
| `target_name_prefix` | `string` | `"app-"` | Short target group name prefix. |
| `health_check_path` | `string` | `required` | Application-owned readiness endpoint. |
| `health_check_matcher` | `string` | `"200"` | Successful HTTP response codes. |
| `tags` | `map(string)` | `{}` | Tags applied to resources created by this module. |

## Outputs

| Name | Purpose |
|---|---|
| `target_group_arn` | Target group to attach to the fleet. |
| `listener_arn` | HTTPS listener for caller-specific forwarding rules. |
| `dns_name` | Load-balancer DNS name. |
| `zone_id` | Alias hosted-zone ID. |

## Example

Illustrative inputs using fixture identifiers. From a consumer under `examples/`, replace existing-resource IDs before any real deployment.

```hcl
module "example" {
  source = "../../modules/alb"
name               = "example-api"
  vpc_id             = "vpc-0123456789abcdef0"
  subnet_ids         = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  security_group_ids = ["sg-0123456789abcdef0"]
  certificate_arn    = "arn:aws:acm:ap-southeast-2:123456789012:certificate/01234567-89ab-cdef-0123-456789abcdef"
  target_port        = 8080
  health_check_path  = "/ready"
}
```

## Boundaries

The module configures no AWS provider or backend. Pass `tags` explicitly when the consumer does not use provider default tags. Each consumer owns its lockfile; module requirements declare compatibility. See `tests/` for a credential-free contract plan.
