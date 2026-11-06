# Verified against the saved pre-refactor plan inventory. No state has been applied.
moved {
  from = module.database.aws_cloudwatch_log_group.bootstrap
  to   = aws_cloudwatch_log_group.bootstrap
}

moved {
  from = module.database.aws_db_parameter_group.this
  to   = module.database.aws_db_parameter_group.this[0]
}

moved {
  from = module.database.aws_iam_role.bootstrap
  to   = aws_iam_role.bootstrap
}

moved {
  from = module.database.aws_iam_role_policy.bootstrap
  to   = aws_iam_role_policy.bootstrap
}

moved {
  from = module.database.aws_lambda_function.bootstrap
  to   = aws_lambda_function.bootstrap
}

moved {
  from = module.database.aws_lambda_invocation.bootstrap
  to   = aws_lambda_invocation.bootstrap
}

moved {
  from = module.database.aws_secretsmanager_secret.app
  to   = aws_secretsmanager_secret.app
}

moved {
  from = module.edge.aws_acm_certificate.origin
  to   = aws_acm_certificate.origin
}

moved {
  from = module.edge.aws_acm_certificate_validation.origin
  to   = aws_acm_certificate_validation.origin
}

moved {
  from = module.edge.aws_cloudfront_distribution.this
  to   = module.cdn.aws_cloudfront_distribution.this
}

moved {
  from = module.edge.aws_cloudfront_function.setup
  to   = aws_cloudfront_function.setup
}

moved {
  from = module.edge.aws_lb.this
  to   = module.alb.aws_lb.this
}

moved {
  from = module.edge.aws_lb_listener.https
  to   = module.alb.aws_lb_listener.https
}

moved {
  from = module.edge.aws_lb_listener_rule.cloudfront
  to   = aws_lb_listener_rule.cloudfront
}

moved {
  from = module.edge.aws_lb_target_group.web
  to   = module.alb.aws_lb_target_group.this
}

moved {
  from = module.edge.random_password.origin
  to   = random_password.origin
}

moved {
  from = module.edge.random_password.setup
  to   = random_password.setup
}

moved {
  from = module.network.aws_internet_gateway.this
  to   = module.network.aws_internet_gateway.this[0]
}

moved {
  from = module.network.aws_network_acl.app
  to   = aws_network_acl.app
}

moved {
  from = module.network.aws_network_acl.data
  to   = aws_network_acl.data
}

moved {
  from = module.network.aws_network_acl.public
  to   = aws_network_acl.public
}

moved {
  from = module.network.aws_route_table.app["0"]
  to   = module.network.aws_route_table.this["app-0"]
}

moved {
  from = module.network.aws_route_table.app["1"]
  to   = module.network.aws_route_table.this["app-1"]
}

moved {
  from = module.network.aws_route_table.data
  to   = module.network.aws_route_table.this["data"]
}

moved {
  from = module.network.aws_route_table.public
  to   = module.network.aws_route_table.this["public"]
}

moved {
  from = module.network.aws_route_table_association.app["0"]
  to   = module.network.aws_route_table_association.this["app-0"]
}

moved {
  from = module.network.aws_route_table_association.app["1"]
  to   = module.network.aws_route_table_association.this["app-1"]
}

moved {
  from = module.network.aws_route_table_association.data["0"]
  to   = module.network.aws_route_table_association.this["data-0"]
}

moved {
  from = module.network.aws_route_table_association.data["1"]
  to   = module.network.aws_route_table_association.this["data-1"]
}

moved {
  from = module.network.aws_route_table_association.public["0"]
  to   = module.network.aws_route_table_association.this["public-0"]
}

moved {
  from = module.network.aws_route_table_association.public["1"]
  to   = module.network.aws_route_table_association.this["public-1"]
}

moved {
  from = module.network.aws_subnet.app["0"]
  to   = module.network.aws_subnet.this["app-0"]
}

moved {
  from = module.network.aws_subnet.app["1"]
  to   = module.network.aws_subnet.this["app-1"]
}

moved {
  from = module.network.aws_subnet.data["0"]
  to   = module.network.aws_subnet.this["data-0"]
}

moved {
  from = module.network.aws_subnet.data["1"]
  to   = module.network.aws_subnet.this["data-1"]
}

moved {
  from = module.network.aws_subnet.public["0"]
  to   = module.network.aws_subnet.this["public-0"]
}

moved {
  from = module.network.aws_subnet.public["1"]
  to   = module.network.aws_subnet.this["public-1"]
}

moved {
  from = module.security.aws_security_group.alb
  to   = module.security_groups["alb"].aws_security_group.this
}

moved {
  from = module.security.aws_security_group.bootstrap
  to   = module.security_groups["bootstrap"].aws_security_group.this
}

moved {
  from = module.security.aws_security_group.db
  to   = module.security_groups["db"].aws_security_group.this
}

moved {
  from = module.security.aws_security_group.efs
  to   = module.security_groups["efs"].aws_security_group.this
}

moved {
  from = module.security.aws_security_group.web
  to   = module.security_groups["web"].aws_security_group.this
}

moved {
  from = module.security.aws_vpc_security_group_egress_rule.alb_web
  to   = aws_vpc_security_group_egress_rule.alb_web
}

moved {
  from = module.security.aws_vpc_security_group_egress_rule.efs
  to   = aws_vpc_security_group_egress_rule.efs
}

moved {
  from = module.security.aws_vpc_security_group_egress_rule.https["bootstrap"]
  to   = aws_vpc_security_group_egress_rule.https["bootstrap"]
}

moved {
  from = module.security.aws_vpc_security_group_egress_rule.https["web"]
  to   = aws_vpc_security_group_egress_rule.https["web"]
}

moved {
  from = module.security.aws_vpc_security_group_egress_rule.mysql["bootstrap"]
  to   = aws_vpc_security_group_egress_rule.mysql["bootstrap"]
}

moved {
  from = module.security.aws_vpc_security_group_egress_rule.mysql["web"]
  to   = aws_vpc_security_group_egress_rule.mysql["web"]
}

moved {
  from = module.security.aws_vpc_security_group_ingress_rule.cloudfront
  to   = aws_vpc_security_group_ingress_rule.cloudfront
}

moved {
  from = module.security.aws_vpc_security_group_ingress_rule.efs
  to   = aws_vpc_security_group_ingress_rule.efs
}

moved {
  from = module.security.aws_vpc_security_group_ingress_rule.mysql["bootstrap"]
  to   = aws_vpc_security_group_ingress_rule.mysql["bootstrap"]
}

moved {
  from = module.security.aws_vpc_security_group_ingress_rule.mysql["web"]
  to   = aws_vpc_security_group_ingress_rule.mysql["web"]
}

moved {
  from = module.security.aws_vpc_security_group_ingress_rule.web
  to   = aws_vpc_security_group_ingress_rule.web
}

moved {
  from = module.storage.aws_efs_access_point.uploads
  to   = module.storage.aws_efs_access_point.this["uploads"]
}

moved {
  from = module.storage.aws_efs_file_system_policy.tls
  to   = module.storage.aws_efs_file_system_policy.this
}

moved {
  from = module.web.aws_cloudwatch_log_group.web
  to   = aws_cloudwatch_log_group.web
}

moved {
  from = module.web.aws_iam_instance_profile.web
  to   = aws_iam_instance_profile.web
}

moved {
  from = module.web.aws_iam_role.web
  to   = aws_iam_role.web
}

moved {
  from = module.web.aws_iam_role_policy.app
  to   = aws_iam_role_policy.app
}

moved {
  from = module.web.aws_iam_role_policy_attachment.ssm
  to   = aws_iam_role_policy_attachment.ssm
}
