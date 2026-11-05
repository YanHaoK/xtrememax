# database module

## Inputs

| Name | Type | Purpose |
|---|---|---|
| `name` | `string` | Resource name prefix. |
| `region` | `string` | Deployment region. |
| `data_subnet_ids` | `list(string)` | Isolated RDS subnets in two AZs. |
| `app_subnet_ids` | `list(string)` | Private NAT-enabled subnets for the initializer. |
| `db_security_group_id` | `string` | Database security group. |
| `bootstrap_security_group_id` | `string` | Initializer security group. |
| `instance_class` | `string` | RDS MySQL instance class. |
| `multi_az` | `bool` | Enable database standby in another AZ. |
| `deletion_protection` | `bool` | Protect database from deletion. |
| `bootstrap_zip_path` | `string` | Locally prepared Lambda ZIP with PyMySQL and RDS CA bundle. |

## Outputs

| Name | Purpose |
|---|---|
| `endpoint` | Private DNS address. |
| `app_secret_arn` | Application secret ARN; output depends on successful initialization. |
