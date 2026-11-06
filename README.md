# Xtremax Cloud Engineer

Application-independent Terraform building blocks plus the school WordPress project that consumes them. **The selected submission is plan-only:** Multi-AZ RDS is enabled and the origin domain remains a documented placeholder. No domain purchase or AWS apply is required for the assessment.

```text
xtremax-cloud-engineer/
|-- modules/
|   |-- network/
|   |-- security-group/
|   |-- rds/
|   |-- efs/
|   |-- alb/
|   |-- cloudfront/
|   `-- ec2-asg/
|-- school-cloud-platform/
|   |-- networking.tf, security.tf, database.tf, storage.tf
|   |-- edge.tf, compute.tf, iam.tf, moved.tf
|   |-- main.tf, variables.tf, outputs.tf, versions.tf
|   |-- templates/                  # Application startup and PHP/Apache files
|   |-- bootstrap/database/         # Application user initializer
|   `-- tests/                      # Assessment/security regressions
|-- examples/http-service/          # Different application, same modules
|-- bootstrap/state/                # Independent state backend lifecycle
|-- scripts/
|-- tests/python/
`-- docs/
```

## Design and use

- [Architecture and security](docs/architecture.md)
- [Module contracts and dependency diagram](docs/modules.md)
- [Refactor and migration considerations](docs/refactoring.md)
- [Validation and evidence](docs/testing.md)
- [Runbook](docs/runbook.md)
- [Team ownership and contribution](CONTRIBUTING.md)
- [Independent HTTP application example](examples/http-service/README.md)

From repository top level:

```powershell
python scripts/prepare.py
python scripts/check.py
terraform -chdir=school-cloud-platform init
terraform -chdir=school-cloud-platform plan '-out=review.tfplan'
python scripts/record_plan_evidence.py
```

Supply actual account, AMI and image inputs in the ignored local variable file; examples contain non-deployable fixture values. Keep the domain placeholder for the plan-only submission. A future deployment needs an owned hostname, DNS/certificate validation and an account plan that supports Multi-AZ RDS.

The module library contains no application bootstrap or schema. School-specific NACLs, SG relationships, IAM, database-user initialization, DNS/certificates, origin verification, installer protection, caching and scaling requirements are composed in the project directory. The same fleet and ALB modules are consumed by the HTTP example with different startup, health path and CPU policies.

Do not reuse a pre-refactor binary plan. `moved.tf` records inspected address transitions, but does not guarantee an existing deployment will avoid replacement. Review a fresh authenticated plan before any future apply. No AWS resources were created or changed by this refactor.

`python scripts/package.py` builds the source/evidence ZIP. State, credentials, raw plans, private variable files, provider caches and build intermediates are excluded; the prepared initializer and its manifest are included.
