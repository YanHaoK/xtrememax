# efs

Encrypted shared storage with named mount targets, caller-defined POSIX access points, backup selection and a filesystem policy. The default policy denies non-TLS access; a custom policy is a deliberate caller-owned replacement and must retain the required protections.

## Inputs

| Name | Type | Default | Purpose |
|---|---|---|---|
| `name` | `string` | `required` | Resource name prefix. |
| `mount_targets` | `map(string)` | `required` | One subnet ID per AZ, keyed by a stable caller identifier. |
| `security_group_ids` | `list(string)` | `required` | Mount-target security group IDs. |
| `kms_key_id` | `string` | `null` | Optional customer-managed encryption key. |
| `access_points` | `map(object({ path = string, uid = number, gid = number, permissions = optional(string, "0755") }))` | `{}` | Caller-specific directory and POSIX identities. |
| `backup_enabled` | `bool` | `true` | Enable automatic filesystem backups. |
| `policy_json` | `string` | `null` | Optional complete filesystem policy; default denies non-TLS access. |
| `tags` | `map(string)` | `{}` | Tags applied to resources created by this module. |

## Outputs

| Name | Purpose |
|---|---|
| `file_system_id` | Filesystem ID. |
| `file_system_arn` | Filesystem ARN. |
| `access_point_ids` | Access point IDs by caller key. |
| `access_point_arns` | Access point ARNs by caller key. |

## Example

Illustrative inputs using fixture identifiers. From a consumer under `examples/`, replace existing-resource IDs before any real deployment.

```hcl
module "example" {
  source = "../../modules/efs"
name               = "example-files"
  mount_targets      = { a = "subnet-0123456789abcdef0", b = "subnet-0123456789abcdef1" }
  security_group_ids = ["sg-0123456789abcdef0"]
  access_points      = { data = { path = "/service-data", uid = 1001, gid = 1001, permissions = "0750" } }
}
```

## Boundaries

The module configures no AWS provider or backend. Pass `tags` explicitly when the consumer does not use provider default tags. Each consumer owns its lockfile; module requirements declare compatibility. See `tests/` for a credential-free contract plan.
