# security module

## Inputs

| Name | Type | Purpose |
|---|---|---|
| `name` | `string` | Resource name prefix. |
| `vpc_id` | `string` | VPC for the application trust boundaries. |

## Outputs

| Name | Purpose |
|---|---|
| `alb_security_group_id` | Security group for alb. |
| `web_security_group_id` | Security group for web. |
| `db_security_group_id` | Security group for db. |
| `efs_security_group_id` | Security group for efs. |
| `bootstrap_security_group_id` | Security group for bootstrap. |
