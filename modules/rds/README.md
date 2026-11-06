# rds

Private encrypted RDS instances for MySQL, MariaDB or PostgreSQL, with caller-owned identities, parameters, storage and log exports. Administrator credentials are managed by RDS; only the secret ARN is returned. Application user initialization is outside this module.

## Inputs

| Name | Type | Default | Purpose |
|---|---|---|---|
| `name` | `string` | `required` | Database identifier and resource prefix. |
| `engine` | `string` | `required` | RDS engine supported by this instance module. |
| `engine_version` | `string` | `required` | Reviewed engine version; minor prefix may allow managed patch selection. |
| `instance_class` | `string` | `required` | RDS instance class. |
| `database_name` | `string` | `null` | Optional initial schema/database; null skips initial creation. |
| `master_username` | `string` | `required` | Administrator identity, supplied by the caller. |
| `subnet_ids` | `list(string)` | `required` | Private subnets across at least two AZs. |
| `security_group_ids` | `list(string)` | `required` | Caller-owned database security boundaries. |
| `multi_az` | `bool` | `true` | Create a standby in another AZ. |
| `backup_retention_days` | `number` | `7` | Automated backup retention. |
| `deletion_protection` | `bool` | `true` | Protect against accidental deletion. |
| `storage` | `object({ allocated = optional(number, 20), maximum = optional(number, 100), type = optional(string, "gp3"), kms_key_id = optional(string) })` | `{}` | Encrypted storage settings; null KMS ID uses the AWS-managed key. |
| `parameter_group` | `object({ family = string, parameters = map(object({ value = string, apply_method = optional(string, "immediate") })) })` | `null` | Optional engine-specific parameters supplied by the caller. |
| `log_exports` | `list(string)` | `[]` | Engine-appropriate log streams to export. |
| `tags` | `map(string)` | `{}` | Tags applied to resources created by this module. |

## Outputs

| Name | Purpose |
|---|---|
| `endpoint` | Private instance hostname. |
| `resource_id` | Stable RDS resource identifier. |
| `master_secret_arn` | RDS-managed administrator secret ARN, not its value. |

## Example

Illustrative inputs using fixture identifiers. From a consumer under `examples/`, replace existing-resource IDs before any real deployment.

```hcl
module "example" {
  source = "../../modules/rds"
name               = "example-database"
  engine             = "postgres"
  engine_version     = "17"
  instance_class     = "db.t4g.micro"
  database_name      = "inventory"
  master_username    = "platform_owner"
  subnet_ids         = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  security_group_ids = ["sg-0123456789abcdef0"]
  parameter_group    = { family = "postgres17", parameters = { "rds.force_ssl" = { value = "1" } } }
}
```

## Boundaries

The module configures no AWS provider or backend. Pass `tags` explicitly when the consumer does not use provider default tags. Each consumer owns its lockfile; module requirements declare compatibility. See `tests/` for a credential-free contract plan.

Storage is always encrypted, access is always private, final snapshots are retained and administrator passwords are always RDS-managed. Engine-specific TLS parameters must be supplied by the consumer: MySQL `require_secure_transport`, PostgreSQL `rds.force_ssl`, etc. The interface intentionally does not accept plaintext administrator passwords. Final snapshot names use a stable random suffix; after a previous final snapshot exists, plan the next unique snapshot name before another replacement/destroy.
