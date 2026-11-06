# network

VPC, caller-defined subnets, route tables, internet/NAT gateways and a deny-all default security group. Subnet CIDRs, AZs and route targets are caller-defined. NACLs are owned by the consumer.

## Inputs

| Name | Type | Default | Purpose |
|---|---|---|---|
| `name` | `string` | `required` | Resource name prefix. |
| `vpc_cidr` | `string` | `required` | IPv4 VPC address range. |
| `create_internet_gateway` | `bool` | `true` | Attach an internet gateway; disable for a completely isolated VPC. |
| `subnets` | `map(object({ cidr = string, availability_zone = string, tier = string, route_table_key = string, assign_public_ip = optional(bool, false) }))` | `required` | Named subnets; tier is an organizational label, not a hardcoded topology. |
| `route_tables` | `map(object({ internet_gateway = optional(bool, false), nat_gateway_key = optional(string) }))` | `{}` | Default IPv4 route per table; neither target means isolated. |
| `nat_gateways` | `map(object({ subnet_key = string }))` | `{}` | Optional NAT gateways keyed independently from subnet names. |
| `tags` | `map(string)` | `{}` | Tags applied to resources created by this module. |

## Outputs

| Name | Purpose |
|---|---|
| `vpc_id` | VPC identifier. |
| `subnet_ids` | Subnet IDs by caller-provided key. |
| `subnet_cidrs` | Subnet CIDRs by key. |
| `route_table_ids` | Route-table IDs by key. |

## Example

Illustrative inputs using fixture identifiers. From a consumer under `examples/`, replace existing-resource IDs before any real deployment.

```hcl
module "example" {
  source = "../../modules/network"
name         = "example-network"
  vpc_cidr     = "10.80.0.0/16"
  subnets      = { entry = { cidr = "10.80.1.0/24", availability_zone = "ap-southeast-2a", tier = "entry", route_table_key = "internet" }, worker = { cidr = "10.80.2.0/24", availability_zone = "ap-southeast-2b", tier = "worker", route_table_key = "internal" } }
  route_tables = { internet = { internet_gateway = true }, internal = {} }
}
```

## Boundaries

The module configures no AWS provider or backend. Pass `tags` explicitly when the consumer does not use provider default tags. Each consumer owns its lockfile; module requirements declare compatibility. See `tests/` for a credential-free contract plan.

IPv4 default routes are intentionally limited to internet/NAT egress. VPN, transit and bespoke routes should be composed by the consumer or introduced in a reviewed interface extension. The inline route representation follows the checked AWS provider schema; use the declared provider minimum and rerun tests during upgrades.
