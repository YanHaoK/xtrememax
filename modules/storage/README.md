# storage module

## Inputs

| Name | Type | Purpose |
|---|---|---|
| `name` | `string` | Resource name prefix. |
| `subnet_ids` | `list(string)` | One data subnet per AZ. |
| `security_group_id` | `string` | EFS security group accepting NFS only from web instances. |

## Outputs

| Name | Purpose |
|---|---|
| `file_system_id` | EFS filesystem ID. |
| `file_system_arn` | EFS ARN for scoped IAM. |
| `access_point_id` | Uploads access point ID. |
| `access_point_arn` | Uploads access point ARN for IAM conditions. |
