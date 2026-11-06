# ec2-asg

Launch template, autoscaling fleet, load-balancer attachments, rolling refresh and optional ASG-average CPU policies. The caller supplies startup instructions and an existing instance profile. IMDSv2, encrypted root volumes and metadata hop limit one are secure defaults.

## Inputs

| Name | Type | Default | Purpose |
|---|---|---|---|
| `name` | `string` | `required` | Resource name prefix. |
| `ami_id` | `string` | `required` | Reviewed AMI matching the chosen instance architecture. |
| `instance_type` | `string` | `required` | EC2 instance type. |
| `subnet_ids` | `list(string)` | `required` | Fleet subnets. |
| `security_group_ids` | `list(string)` | `required` | Caller-owned fleet security groups. |
| `instance_profile_arn` | `string` | `required` | Caller-managed EC2 instance profile ARN. |
| `user_data` | `string` | `""` | Rendered startup instructions; never include plaintext credentials. |
| `target_group_arns` | `list(string)` | `[]` | Optional application load-balancer target groups. |
| `min_size` | `number` | `required` | Minimum fleet capacity. |
| `max_size` | `number` | `required` | Maximum fleet capacity. |
| `desired_capacity` | `number` | `required` | Initial capacity; later scaling changes are not overwritten. |
| `health_check_type` | `string` | `"EC2"` | EC2 or ELB health checks. |
| `health_check_grace_period` | `number` | `300` | Startup grace period in seconds. |
| `minimum_healthy_targets` | `number` | `0` | Initial healthy ELB target count; zero disables ELB creation wait. |
| `wait_for_capacity_timeout` | `string` | `"20m"` | Maximum Terraform capacity wait. |
| `scaling_policies` | `map(object({ adjustment = number, threshold = number, comparison = string, period = optional(number, 60), evaluation_periods = number, cooldown = optional(number, 300) }))` | `{}` | Optional ASG-average CPU alarm policies; all evaluation periods must breach. |
| `tags` | `map(string)` | `{}` | Tags applied to resources created by this module. |

## Outputs

| Name | Purpose |
|---|---|
| `asg_name` | Fleet identifier. |
| `launch_template_id` | Launch template ID. |
| `capacity` | Configured fleet bounds and initial healthy-target requirement. |
| `cpu_alarms` | CPU alarm contract for consumer verification. |

## Example

Illustrative inputs using fixture identifiers. From a consumer under `examples/`, replace existing-resource IDs before any real deployment.

```hcl
module "example" {
  source = "../../modules/ec2-asg"
name                 = "example-workers"
  ami_id               = "ami-0123456789abcdef0"
  instance_type        = "t3.small"
  subnet_ids           = ["subnet-0123456789abcdef0"]
  security_group_ids   = ["sg-0123456789abcdef0"]
  instance_profile_arn = "arn:aws:iam::123456789012:instance-profile/example"
  min_size             = 2
  max_size             = 6
  desired_capacity     = 2
  user_data            = "#!/bin/bash\necho service"
  scaling_policies     = { add = { adjustment = 2, threshold = 65, comparison = "GreaterThanThreshold", period = 60, evaluation_periods = 5 } }
}
```

## Boundaries

The module configures no AWS provider or backend. Pass `tags` explicitly when the consumer does not use provider default tags. Each consumer owns its lockfile; module requirements declare compatibility. See `tests/` for a credential-free contract plan.

The ASG retains ownership of desired capacity after creation (`ignore_changes`). Set `minimum_healthy_targets` when using ELB health checks. CPU policies are optional and have no application thresholds by default. Detailed monitoring is enabled. Instance refresh retains 100% healthy capacity and allows up to 200% during rollout; quotas and budgets must allow the surge. Consumers needing another scaling metric should add a separate project policy rather than grow this interface speculatively.
