# network module

## Inputs

| Name | Type | Purpose |
|---|---|---|
| `name` | `string` | Resource name prefix. |
| `vpc_cidr` | `string` | IPv4 /16 address space. |
| `availability_zones` | `list(string)` | Two distinct AZ names. |
| `single_nat_gateway` | `bool` | Use one NAT for lower cost, sacrificing AZ independence. |

## Outputs

| Name | Purpose |
|---|---|
| `vpc_id` | VPC identifier. |
| `public_subnet_ids` | Public subnet IDs, in stable AZ order. |
| `app_subnet_ids` | Private application subnet IDs. |
| `data_subnet_ids` | Isolated database and EFS subnet IDs. |
