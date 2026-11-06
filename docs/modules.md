# Shared infrastructure and project composition

| Shared module | Capability | Important caller inputs | Outputs |
|---|---|---|---|
| `network` | VPC, subnets, routes, optional NAT/IGW | CIDR, named subnet/AZ definitions, route tables, NAT placement | VPC ID, subnet CIDRs/IDs, route-table IDs |
| `security-group` | One boundary and optional rule maps | VPC, names, IPv4/IPv6/group/prefix-list selectors | ID, ARN |
| `rds` | Private encrypted managed database | Engine/version, schema, master username, subnet/SGs, storage, parameters, backups, availability | Endpoint, resource ID, administrator secret ARN |
| `efs` | Shared filesystem and access points | Mount targets, SGs, paths/POSIX identity, encryption key, policy, backups | Filesystem and access-point IDs/ARNs |
| `alb` | HTTPS load balancer, listener, target group | Issued cert, subnets/SGs, port/protocol, health path | Listener/target ARNs, DNS/zone |
| `cloudfront` | HTTPS custom-origin distribution | Origin, cache/request/header policies, paths/functions, optional viewer cert | Hostname, URL, distribution ID |
| `ec2-asg` | EC2 fleet and CPU alarm policies | AMI/type, instance profile, user-data, target groups, capacity, health settings, policies | Fleet/template IDs, capacity and alarm contracts |

Every module README lists typed inputs, defaults, outputs, a usage example, secure defaults and scope limits. Modules declare provider compatibility and tagging, but never configure credentials, a provider region or a backend.

## Dependency diagram

```mermaid
flowchart LR
  P[School project inputs and composition] --> N[network]
  N --> S[security-group x5]
  P --> R[rds]
  P --> F[efs]
  P --> A[alb]
  P --> C[cloudfront]
  P --> W[ec2-asg]
  N -->|Subnets and VPC| R
  N --> F
  N --> A
  N --> W
  S -->|IDs; project owns traffic rules| R
  S --> F
  S --> A
  S --> W
  R -->|Master secret ARN and endpoint| I[Project database initializer]
  I -->|Scoped app secret; ready postcondition| B[Project user-data and IAM]
  F -->|Filesystem and uploads access point| B
  C -->|Canonical site URL| B
  B -->|Rendered startup; instance profile| W
  A -->|Target group| W
  A -->|DNS and listener| E[Project ACM DNS and origin rule]
  E -->|Origin verification and caching choices| C
```

The diagram shows logical inputs, not a Terraform cycle. The initializer is a project resource, the origin hostname is an input, and the CDN does not depend on the web fleet. The project supplies the CDN URL to startup after edge resources exist.

## Project files

- `networking.tf`: school subnet layout, NAT selection and the three NACLs.
- `security.tf`: group purposes, CloudFront prefix-list lookup and SG-to-SG relationships. Group creation uses the module; separate rules avoid a self-referencing `for_each` module topology.
- `database.tf`: RDS consumption, app-secret container, initializer Lambda/logs/invocation and readiness postcondition.
- `storage.tf`: uploads access-point directory and POSIX identity.
- `edge.tf`: ACM/DNS, temporary setup function, origin verification rule, policy lookups and CDN caching choices.
- `iam.tf`: initializer and application roles/policies, log group and instance profile.
- `compute.tf`: rendered application startup and exact assessment scaling values.
- `templates/` and `bootstrap/database/`: application code, outside the infrastructure library.
- `moved.tf`: inspected old-to-new managed-resource addresses.

The library is deliberately limited to these capabilities. It does not expose every AWS attribute or include a generic Lambda framework, identity framework or application deployment framework. Specialized resources can be declared directly in the project. Another project can use only the capabilities it needs, as the HTTP example does.
