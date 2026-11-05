# Module design and contracts

## Why these boundaries

Module boundaries follow ownership and lifecycle. A network can outlive an application release; a database has recovery and credential concerns; a fleet handles replacement and scaling; edge delivery owns DNS, certificates and request routing. A separate security module owns the traffic relationships so application, database and edge modules do not create circular security-group dependencies.

The database initializer belongs inside `database` because its purpose is preparing that database's application identity. NAT gateways and route tables remain inside `network`; creating a module for every resource would add indirection without a reusable capability. There are no unnecessary nested modules.

Modules are reusable within this architecture family. They are intentionally opinionated: two-AZ networking, MySQL, WordPress uploads, and the exercise's scaling policy. Reuse does not mean every AWS option must become an input. A broader organization-wide library would version these modules separately and generalize only requirements demonstrated by additional consumers.

## Module dependency diagram

```mermaid
flowchart LR
  Root[Root environment composition] --> N[network]
  Root --> S[security]
  Root --> D[database]
  Root --> F[storage]
  Root --> E[edge]
  Root --> W[web]
  N -->|VPC ID| S
  N -->|VPC and public subnets| E
  N -->|Private and data subnets| D
  N -->|Data subnets| F
  N -->|Private subnets| W
  S -->|ALB SG| E
  S -->|DB and initializer SGs| D
  S -->|EFS SG| F
  S -->|Web SG| W
  D -->|Application secret ARN, after initialization| W
  F -->|Filesystem and access point IDs/ARNs| W
  E -->|Target group ARN and canonical URL| W
```

## Inputs and outputs

| Module | Responsibility | Main inputs | Main outputs |
|---|---|---|---|
| `network` | Addressing, subnet tiers and routes, NAT and NACLs | Name, /16 CIDR, AZ list, single-NAT switch | VPC ID, public/app/data subnet ID lists |
| `security` | Service traffic boundaries | Name, VPC ID | ALB, web, DB, EFS and initializer SG IDs |
| `database` | Private RDS, backups, administrator secret management, scoped app-user initialization | Data/app subnets, two SGs, instance class, Multi-AZ/protection switches, Lambda ZIP | Private endpoint, initialized application secret ARN |
| `storage` | Durable upload filesystem | Data subnets, EFS SG, name | Filesystem and access point IDs/ARNs |
| `edge` | Origin DNS/certificate, HTTPS ALB, CDN, temporary installer gate | VPC/public subnets, ALB SG, origin hostname, optional Route 53 zone, setup/protection switches | Target group ARN, website URL, DNS validation records, sensitive setup password |
| `web` | Instance IAM, repeatable bootstrap, ASG and scaling | AMI/image pins, instance type, app subnets/SG, target group, site URL, app secret ARN, EFS identifiers, initial capacity | ASG name, instance role ARN |

Every input/output, including types and descriptions, is listed in the module READMEs and Terraform declarations. Child modules declare provider requirements but do not configure providers. The root owns provider configuration and default tags.

## Deployment-root files

These files reside in `live/school/interview/ap-southeast-2`, not at repository top level.

- `main.tf` connects output contracts to input contracts. Explicit dependencies only cover readiness not represented by a simple ID: NAT routes, EFS mount targets and completed database initialization.
- `variables.tf` defines environment choices and rejects invalid names, unpinned images, incorrect CIDR size, duplicate AZs and capacity outside 1-4.
- `terraform.tfvars.example` illustrates the input file without pretending placeholders are actual account values.
- `outputs.tf` exposes useful operator values without exporting credential contents. The setup gate password is an explicitly sensitive exception.
- `versions.tf` constrains compatible provider versions. `.terraform.lock.hcl` records the versions actually checked. Upgrade via a reviewed `terraform init -upgrade`, not an unreviewed lock-file deletion.

## Lifecycle considerations

Keep the two-AZ list order stable: subnet addresses are tied to indices. Changing CIDRs, AZ ordering or identifiers may replace infrastructure. Read the complete plan before applying.

The root is one environment state for this exercise; modules are logical boundaries, not separate states. Separate states become useful when ownership or release lifecycles differ, but add dependency and coordination costs. Start with separate environment state keys and split further only when justified.

The state bootstrap is a separate root because the application must not delete its own state store. Preserve and back up its initial local state separately. An existing organization-managed state bucket can replace this bootstrap entirely.

## Multiple teams

See [repository conventions](../CONTRIBUTING.md) for ownership, separate live roots, state isolation, promotion and shared-module compatibility. Each live root owns its provider lock and account guard. Shared modules remain provider-independent.
