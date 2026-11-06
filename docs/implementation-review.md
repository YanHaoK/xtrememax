# Bootstrap and network review

This review distinguishes source-level dependency checks and mock plan assertions from live verification. No resources have been applied.

## Bootstrap sequence

| Stage | Dependency and check | Live status |
|---|---|---|
| Outbound networking | Project database initializer and web module depend on completed network module, including NAT routes. Private HTTPS egress and ephemeral returns are tested in planned NACLs. | Untested |
| Database | RDS must exist before the Lambda receives its host and managed administrator-secret ARN. The parameter group requires secure transport. | Untested |
| Application identity | Invocation creates a schema-scoped user and shared salts. Its postcondition requires `status=ready`; the fleet explicitly depends on that invocation. Password/SQL retry behavior has unit tests with doubles. | Untested against AWS/MySQL |
| Shared uploads | Web module explicitly depends on the storage module, including both mount targets and the access point. | Untested |
| Instance permissions | ASG depends on application and SSM role policies. Secret contents are retrieved only on the host at runtime. IAM propagation can still cause transient failures; systemd retries the service. | Untested |
| Mount before container | The service checks/mounts EFS before fetching the app secret and starting Docker; a failed mount prevents the container from using a local uploads fallback. Mount uses TLS, IAM and the access point. | Untested |
| Application startup | Pinned image, read-only config/secret/CA mounts, shared uploads and canonical CloudFront URL are passed to Docker. PHP config and health files pass syntax lint; user-data is syntax-checked after Terraform rendering. | Container startup untested |
| Readiness | ALB health checks test DB TLS and writable uploads without requiring the WordPress installer to be completed. Initial ASG creation waits for the initial desired number of healthy ELB targets. | No healthy targets observed |

The script installs Docker/EFS utilities during cloud-init; a package-install failure before systemd setup still requires operator diagnosis. Health checks depending on shared DB/EFS outages can also cause replacement churn. These are operational limitations to test before a production deployment.

## NACL request and return paths

NACLs are stateless. These paths were checked against the configured subnet CIDRs, direction and destination ports. Security groups separately restrict workload identity.

| Flow | Request path | Return path |
|---|---|---|
| CloudFront to ALB | Public ingress TCP 443 | Public egress TCP 1024-65535 |
| ALB to web | Public egress TCP 80 to app CIDRs; app ingress TCP 80 from public CIDRs | App egress TCP 1024-65535 to public CIDRs; public ingress ephemeral TCP |
| Web/initializer to HTTPS endpoints via NAT | App egress TCP 443; public/NAT ingress and egress TCP 443 | Public/NAT ingress and egress TCP 1024-65535; app ingress ephemeral TCP from the remote address |
| Web/initializer to MySQL | App egress TCP 3306 to data CIDRs; data ingress TCP 3306 from app CIDRs | Data egress TCP 1024-65535 to app CIDRs; app ingress ephemeral TCP |
| Web to EFS | App egress TCP 2049 to data CIDRs; data ingress TCP 2049 from app CIDRs | Data egress TCP 1024-65535 to app CIDRs; app ingress ephemeral TCP |

The additional Terraform test covers HTTPS, HTTP origin traffic, MySQL/NFS, both app/data subnet pairs, and boundary/midrange ephemeral ports (1024, 49152, 65535). It also checks that broad ephemeral allowances do not expose app HTTP or data ingress to the world. This verifies rule intent, not packet delivery, DNS propagation, service health or IAM authorization.

AWS documents ephemeral ports 1024-65535 for NAT gateways, ELB and Lambda: [Custom network ACLs](https://docs.aws.amazon.com/vpc/latest/userguide/custom-network-acl.html).

## Selected assessment trade-offs

- Multi-AZ RDS is restored for database availability in the design. The current AWS Free plan is not the deployment target for that setting.
- The origin domain stays a placeholder because this submission stops at a plan. Future deployment requires an owned hostname, ACM DNS validation and origin DNS routing; apply can otherwise stall while other resources incur usage.
- `Owner` is set to the user's known GitHub handle, `YanHaoK`, rather than an unresolved example tag.
- Kubernetes, WAF, Redis and additional monitoring services are not added to this exercise.

## Refactor ownership

All request topology, NACLs, initializer, application IAM, secret integration and startup templates described here are now project-owned. Shared modules receive infrastructure inputs only. See `docs/modules.md` and `docs/refactoring.md` for the actual boundaries and migration review.
