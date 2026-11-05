# web module

## Inputs

| Name | Type | Purpose |
|---|---|---|
| `name` | `string` | Resource name prefix. |
| `region` | `string` | AWS region for runtime API calls. |
| `ami_id` | `string` | Pinned x86_64 AL2023 AMI ID. |
| `wordpress_image` | `string` | Pinned official WordPress Apache image digest. |
| `instance_type` | `string` | x86_64 EC2 instance type. |
| `subnet_ids` | `list(string)` | Private application subnets. |
| `security_group_id` | `string` | Application security group. |
| `target_group_arn` | `string` | ALB target group ARN. |
| `site_url` | `string` | Canonical HTTPS website URL. |
| `desired_capacity` | `number` | Initial capacity; autoscaling owns later adjustments. |
| `app_secret_arn` | `string` | Only the schema-scoped application secret, never the master secret. |
| `efs_id` | `string` | Uploads filesystem ID. |
| `efs_arn` | `string` | Uploads filesystem ARN for IAM. |
| `efs_access_point_id` | `string` | Access point for mounting. |
| `efs_access_point_arn` | `string` | Access point ARN for IAM conditions. |

## Outputs

| Name | Purpose |
|---|---|
| `asg_name` | Auto Scaling group identifier. |
| `role_arn` | Instance role ARN for audit. |
