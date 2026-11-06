# Independent HTTP-service reuse example

This example uses the exact same `security-group`, `alb` and `ec2-asg` modules as the school platform. It starts a Python standard-library HTTP server on port 8080, reports readiness at `/ready`, scales between 1 and 3, and uses its own 65%/25% CPU thresholds and 5/10-period windows. It has no application-specific schemas, secrets, shared storage or PHP configuration.

It uses existing VPC/subnets, an existing issued regional certificate and an existing instance profile. Supply private fleet subnets and separate public ALB subnets. No downloads or AWS API calls are required by its startup script; an AL2023 image supplies Python. The sample server is a reuse demonstration, not a production application server.

The SG modules reference each other's IDs for the two allowed application directions. Default deny and the ALB rejecting default action are retained; the project adds its own explicit forwarding rule. Backend certificates and resource IDs in tests are fixtures.

```sh
terraform init -backend=false
terraform validate
terraform test
```

Tests use mock providers and plan-only runs. Do not apply the example merely to verify reuse; a real apply would create chargeable resources and requires actual existing IDs and certificate ownership. The repository-wide `scripts/check.py` also validates and tests this consumer.
