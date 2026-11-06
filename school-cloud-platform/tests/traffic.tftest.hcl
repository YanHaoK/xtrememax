mock_provider "aws" {}
mock_provider "random" {}
variables {
  aws_account_id     = "123456789012"
  origin_domain_name = "origin.school.example.org"
  ami_id             = "ami-0123456789abcdef0"
  wordpress_image    = "wordpress@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
}
run "request_and_return_paths" {
  command = plan
  assert {
    condition = alltrue([for port in [443, 1024, 49152, 65535] :
      anytrue([for rule in aws_network_acl.public.ingress : rule.action == "allow" && rule.protocol == "tcp" && rule.cidr_block == "0.0.0.0/0" && rule.from_port <= port && rule.to_port >= port]) &&
      anytrue([for rule in aws_network_acl.public.egress : rule.action == "allow" && rule.protocol == "tcp" && rule.cidr_block == "0.0.0.0/0" && rule.from_port <= port && rule.to_port >= port])
    ])
    error_message = "Public ALB/NAT subnets must permit HTTPS and the full ephemeral return range in both directions."
  }
  assert {
    condition = alltrue([for subnet in local.public_subnets :
      anytrue([for rule in aws_network_acl.app.ingress : rule.action == "allow" && rule.cidr_block == subnet.cidr_block && rule.from_port <= 80 && rule.to_port >= 80]) &&
      alltrue([for port in [1024, 49152, 65535] : anytrue([for rule in aws_network_acl.app.egress : rule.action == "allow" && rule.cidr_block == subnet.cidr_block && rule.from_port <= port && rule.to_port >= port])])
      ]) && alltrue([for subnet in local.app_subnets :
      anytrue([for rule in aws_network_acl.public.egress : rule.action == "allow" && rule.cidr_block == subnet.cidr_block && rule.from_port <= 80 && rule.to_port >= 80])
    ])
    error_message = "ALB-to-web HTTP and web-to-ALB ephemeral response paths must work in both AZs."
  }
  assert {
    condition = anytrue([for rule in aws_network_acl.app.egress : rule.action == "allow" && rule.cidr_block == "0.0.0.0/0" && rule.from_port <= 443 && rule.to_port >= 443]) && alltrue([for port in [1024, 49152, 65535] :
      anytrue([for rule in aws_network_acl.app.ingress : rule.action == "allow" && rule.cidr_block == "0.0.0.0/0" && rule.from_port <= port && rule.to_port >= port])
    ])
    error_message = "Private workloads need HTTPS egress and ephemeral responses from remote addresses through NAT."
  }
  assert {
    condition = alltrue([for subnet in local.data_subnets : alltrue([for port in [3306, 2049] :
      anytrue([for rule in aws_network_acl.app.egress : rule.action == "allow" && rule.cidr_block == subnet.cidr_block && rule.from_port <= port && rule.to_port >= port])
      ])]) && alltrue([for subnet in local.app_subnets : alltrue([for port in [3306, 2049] :
      anytrue([for rule in aws_network_acl.data.ingress : rule.action == "allow" && rule.cidr_block == subnet.cidr_block && rule.from_port <= port && rule.to_port >= port])
      ]) && alltrue([for port in [1024, 49152, 65535] :
      anytrue([for rule in aws_network_acl.data.egress : rule.action == "allow" && rule.cidr_block == subnet.cidr_block && rule.from_port <= port && rule.to_port >= port])
    ])])
    error_message = "MySQL/NFS requests and data-tier ephemeral responses must be permitted for both app subnets."
  }
  assert {
    condition     = !anytrue([for rule in aws_network_acl.data.ingress : rule.action == "allow" && rule.cidr_block == "0.0.0.0/0"]) && !anytrue([for rule in aws_network_acl.app.ingress : rule.action == "allow" && rule.from_port <= 80 && rule.to_port >= 80 && rule.cidr_block == "0.0.0.0/0"])
    error_message = "Return-traffic allowances must not expose web HTTP or data services directly to the internet."
  }
}
