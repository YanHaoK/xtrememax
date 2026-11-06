# Refactor resource inventory comparison

Comparison source: the user-generated pre-refactor authenticated plan versus the refactored school root with mock providers. Mock AMI, digest and account fixtures differ intentionally; this is not an authenticated post-refactor or state-aware migration plan.

- Managed resources before/after: **79 / 79**.
- Inspected mappings: **60 moved**, **19 retained addresses**.
- Every old managed address maps to exactly one new managed address; there are no unmapped additions or omissions.
- Per-resource-type counts match, and selected known security, scaling, health, storage and runtime settings were compared below. Computed ARN/ID/policy values and mock fixtures are not treated as equality evidence.
- Selected known attributes examined: **116**. Differences found: **1**.

## Resource types

| Type | Before | After |
|---|---:|---:|
| `aws_acm_certificate` | 1 | 1 |
| `aws_acm_certificate_validation` | 1 | 1 |
| `aws_autoscaling_group` | 1 | 1 |
| `aws_autoscaling_policy` | 2 | 2 |
| `aws_cloudfront_distribution` | 1 | 1 |
| `aws_cloudfront_function` | 1 | 1 |
| `aws_cloudwatch_log_group` | 2 | 2 |
| `aws_cloudwatch_metric_alarm` | 2 | 2 |
| `aws_db_instance` | 1 | 1 |
| `aws_db_parameter_group` | 1 | 1 |
| `aws_db_subnet_group` | 1 | 1 |
| `aws_default_security_group` | 1 | 1 |
| `aws_efs_access_point` | 1 | 1 |
| `aws_efs_backup_policy` | 1 | 1 |
| `aws_efs_file_system` | 1 | 1 |
| `aws_efs_file_system_policy` | 1 | 1 |
| `aws_efs_mount_target` | 2 | 2 |
| `aws_eip` | 2 | 2 |
| `aws_iam_instance_profile` | 1 | 1 |
| `aws_iam_role` | 2 | 2 |
| `aws_iam_role_policy` | 2 | 2 |
| `aws_iam_role_policy_attachment` | 1 | 1 |
| `aws_internet_gateway` | 1 | 1 |
| `aws_lambda_function` | 1 | 1 |
| `aws_lambda_invocation` | 1 | 1 |
| `aws_launch_template` | 1 | 1 |
| `aws_lb` | 1 | 1 |
| `aws_lb_listener` | 1 | 1 |
| `aws_lb_listener_rule` | 1 | 1 |
| `aws_lb_target_group` | 1 | 1 |
| `aws_nat_gateway` | 2 | 2 |
| `aws_network_acl` | 3 | 3 |
| `aws_route_table` | 4 | 4 |
| `aws_route_table_association` | 6 | 6 |
| `aws_secretsmanager_secret` | 1 | 1 |
| `aws_security_group` | 5 | 5 |
| `aws_subnet` | 6 | 6 |
| `aws_vpc` | 1 | 1 |
| `aws_vpc_security_group_egress_rule` | 6 | 6 |
| `aws_vpc_security_group_ingress_rule` | 5 | 5 |
| `random_id` | 1 | 1 |
| `random_password` | 2 | 2 |

## Known compared differences

- `module.web.aws_autoscaling_group.web` / `min_elb_capacity`: `null` -> `2`.

## Intentional changes and limits

- Restored Multi-AZ source versus the older Single-AZ plan is a prior assessment choice; `multi_az` is intentionally not counted as a preserved field.
- Fleet/launch-template tags now propagate caller tags; the isolated route-table Name label and generated alarm descriptions are metadata differences. A new launch-template version may trigger a real rolling refresh.
- Application templates and initializer were copied without changing their bytes; IAM action sets and resource scopes were relocated, not broadened.
- Unknown policy/ARN fields, create authorization, actual replacement actions and runtime behavior need a fresh authenticated and, for existing resources, state-aware plan.

## Inspected address mapping

| Old address | New address |
|---|---|
| `module.database.aws_cloudwatch_log_group.bootstrap` | `aws_cloudwatch_log_group.bootstrap` |
| `module.database.aws_db_instance.this` | `module.database.aws_db_instance.this` |
| `module.database.aws_db_parameter_group.this` | `module.database.aws_db_parameter_group.this[0]` |
| `module.database.aws_db_subnet_group.this` | `module.database.aws_db_subnet_group.this` |
| `module.database.aws_iam_role.bootstrap` | `aws_iam_role.bootstrap` |
| `module.database.aws_iam_role_policy.bootstrap` | `aws_iam_role_policy.bootstrap` |
| `module.database.aws_lambda_function.bootstrap` | `aws_lambda_function.bootstrap` |
| `module.database.aws_lambda_invocation.bootstrap` | `aws_lambda_invocation.bootstrap` |
| `module.database.aws_secretsmanager_secret.app` | `aws_secretsmanager_secret.app` |
| `module.database.random_id.snapshot` | `module.database.random_id.snapshot` |
| `module.edge.aws_acm_certificate.origin` | `aws_acm_certificate.origin` |
| `module.edge.aws_acm_certificate_validation.origin` | `aws_acm_certificate_validation.origin` |
| `module.edge.aws_cloudfront_distribution.this` | `module.cdn.aws_cloudfront_distribution.this` |
| `module.edge.aws_cloudfront_function.setup` | `aws_cloudfront_function.setup` |
| `module.edge.aws_lb.this` | `module.alb.aws_lb.this` |
| `module.edge.aws_lb_listener.https` | `module.alb.aws_lb_listener.https` |
| `module.edge.aws_lb_listener_rule.cloudfront` | `aws_lb_listener_rule.cloudfront` |
| `module.edge.aws_lb_target_group.web` | `module.alb.aws_lb_target_group.this` |
| `module.edge.random_password.origin` | `random_password.origin` |
| `module.edge.random_password.setup` | `random_password.setup` |
| `module.network.aws_default_security_group.this` | `module.network.aws_default_security_group.this` |
| `module.network.aws_eip.nat["0"]` | `module.network.aws_eip.nat["0"]` |
| `module.network.aws_eip.nat["1"]` | `module.network.aws_eip.nat["1"]` |
| `module.network.aws_internet_gateway.this` | `module.network.aws_internet_gateway.this[0]` |
| `module.network.aws_nat_gateway.this["0"]` | `module.network.aws_nat_gateway.this["0"]` |
| `module.network.aws_nat_gateway.this["1"]` | `module.network.aws_nat_gateway.this["1"]` |
| `module.network.aws_network_acl.app` | `aws_network_acl.app` |
| `module.network.aws_network_acl.data` | `aws_network_acl.data` |
| `module.network.aws_network_acl.public` | `aws_network_acl.public` |
| `module.network.aws_route_table.app["0"]` | `module.network.aws_route_table.this["app-0"]` |
| `module.network.aws_route_table.app["1"]` | `module.network.aws_route_table.this["app-1"]` |
| `module.network.aws_route_table.data` | `module.network.aws_route_table.this["data"]` |
| `module.network.aws_route_table.public` | `module.network.aws_route_table.this["public"]` |
| `module.network.aws_route_table_association.app["0"]` | `module.network.aws_route_table_association.this["app-0"]` |
| `module.network.aws_route_table_association.app["1"]` | `module.network.aws_route_table_association.this["app-1"]` |
| `module.network.aws_route_table_association.data["0"]` | `module.network.aws_route_table_association.this["data-0"]` |
| `module.network.aws_route_table_association.data["1"]` | `module.network.aws_route_table_association.this["data-1"]` |
| `module.network.aws_route_table_association.public["0"]` | `module.network.aws_route_table_association.this["public-0"]` |
| `module.network.aws_route_table_association.public["1"]` | `module.network.aws_route_table_association.this["public-1"]` |
| `module.network.aws_subnet.app["0"]` | `module.network.aws_subnet.this["app-0"]` |
| `module.network.aws_subnet.app["1"]` | `module.network.aws_subnet.this["app-1"]` |
| `module.network.aws_subnet.data["0"]` | `module.network.aws_subnet.this["data-0"]` |
| `module.network.aws_subnet.data["1"]` | `module.network.aws_subnet.this["data-1"]` |
| `module.network.aws_subnet.public["0"]` | `module.network.aws_subnet.this["public-0"]` |
| `module.network.aws_subnet.public["1"]` | `module.network.aws_subnet.this["public-1"]` |
| `module.network.aws_vpc.this` | `module.network.aws_vpc.this` |
| `module.security.aws_security_group.alb` | `module.security_groups["alb"].aws_security_group.this` |
| `module.security.aws_security_group.bootstrap` | `module.security_groups["bootstrap"].aws_security_group.this` |
| `module.security.aws_security_group.db` | `module.security_groups["db"].aws_security_group.this` |
| `module.security.aws_security_group.efs` | `module.security_groups["efs"].aws_security_group.this` |
| `module.security.aws_security_group.web` | `module.security_groups["web"].aws_security_group.this` |
| `module.security.aws_vpc_security_group_egress_rule.alb_web` | `aws_vpc_security_group_egress_rule.alb_web` |
| `module.security.aws_vpc_security_group_egress_rule.efs` | `aws_vpc_security_group_egress_rule.efs` |
| `module.security.aws_vpc_security_group_egress_rule.https["bootstrap"]` | `aws_vpc_security_group_egress_rule.https["bootstrap"]` |
| `module.security.aws_vpc_security_group_egress_rule.https["web"]` | `aws_vpc_security_group_egress_rule.https["web"]` |
| `module.security.aws_vpc_security_group_egress_rule.mysql["bootstrap"]` | `aws_vpc_security_group_egress_rule.mysql["bootstrap"]` |
| `module.security.aws_vpc_security_group_egress_rule.mysql["web"]` | `aws_vpc_security_group_egress_rule.mysql["web"]` |
| `module.security.aws_vpc_security_group_ingress_rule.cloudfront` | `aws_vpc_security_group_ingress_rule.cloudfront` |
| `module.security.aws_vpc_security_group_ingress_rule.efs` | `aws_vpc_security_group_ingress_rule.efs` |
| `module.security.aws_vpc_security_group_ingress_rule.mysql["bootstrap"]` | `aws_vpc_security_group_ingress_rule.mysql["bootstrap"]` |
| `module.security.aws_vpc_security_group_ingress_rule.mysql["web"]` | `aws_vpc_security_group_ingress_rule.mysql["web"]` |
| `module.security.aws_vpc_security_group_ingress_rule.web` | `aws_vpc_security_group_ingress_rule.web` |
| `module.storage.aws_efs_access_point.uploads` | `module.storage.aws_efs_access_point.this["uploads"]` |
| `module.storage.aws_efs_backup_policy.this` | `module.storage.aws_efs_backup_policy.this` |
| `module.storage.aws_efs_file_system.this` | `module.storage.aws_efs_file_system.this` |
| `module.storage.aws_efs_file_system_policy.tls` | `module.storage.aws_efs_file_system_policy.this` |
| `module.storage.aws_efs_mount_target.this["0"]` | `module.storage.aws_efs_mount_target.this["0"]` |
| `module.storage.aws_efs_mount_target.this["1"]` | `module.storage.aws_efs_mount_target.this["1"]` |
| `module.web.aws_autoscaling_group.web` | `module.web.aws_autoscaling_group.web` |
| `module.web.aws_autoscaling_policy.cpu["down"]` | `module.web.aws_autoscaling_policy.cpu["down"]` |
| `module.web.aws_autoscaling_policy.cpu["up"]` | `module.web.aws_autoscaling_policy.cpu["up"]` |
| `module.web.aws_cloudwatch_log_group.web` | `aws_cloudwatch_log_group.web` |
| `module.web.aws_cloudwatch_metric_alarm.cpu["down"]` | `module.web.aws_cloudwatch_metric_alarm.cpu["down"]` |
| `module.web.aws_cloudwatch_metric_alarm.cpu["up"]` | `module.web.aws_cloudwatch_metric_alarm.cpu["up"]` |
| `module.web.aws_iam_instance_profile.web` | `aws_iam_instance_profile.web` |
| `module.web.aws_iam_role.web` | `aws_iam_role.web` |
| `module.web.aws_iam_role_policy.app` | `aws_iam_role_policy.app` |
| `module.web.aws_iam_role_policy_attachment.ssm` | `aws_iam_role_policy_attachment.ssm` |
| `module.web.aws_launch_template.web` | `module.web.aws_launch_template.web` |
