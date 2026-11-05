# Shared AWS infrastructure repository

Reusable Terraform modules and explicitly separated live deployments. The first workload is the Xtremax school WordPress exercise in **Sydney (`ap-southeast-2`)**.

**Deployment status:** no AWS application resources have been deployed. Account authentication, real deployment inputs and a DNS name for the HTTPS origin are prerequisites. Mock test evidence is not an authenticated AWS plan.

## Repository layout

```text
.
|-- live/school/interview/ap-southeast-2/  # Deployable Terraform root
|   |-- main.tf                          # Composes shared modules
|   |-- variables.tf                     # Account/environment contract
|   |-- versions.tf                      # Providers and account guard
|   |-- outputs.tf                       # Operator outputs
|   |-- .terraform.lock.hcl
|   |-- backend.*.example
|   |-- terraform.tfvars.example
|   `-- tests/                           # Environment composition tests
|-- modules/                             # Shared capabilities
|   |-- network/
|   |-- security/
|   |-- database/
|   |-- storage/
|   |-- edge/
|   `-- web/
|-- bootstrap/state/                     # Independent backend lifecycle
|-- scripts/                             # Prepare, resolve, validate, package
|-- tests/python/                        # Initializer unit tests
|-- .github/workflows/                   # Credential-free PR validation
|-- docs/                                # Architecture and evidence
`-- build/                               # Generated initializer package
```

There is no deployable Terraform configuration at repository top level. Run Terraform against an explicit `live/<workload>/<environment>/<region>` directory. Shared modules do not configure credentials, accounts or backends.

## First steps

- [Team responsibilities and conventions](CONTRIBUTING.md)
- [Sydney environment](live/school/interview/ap-southeast-2/README.md)
- [Architecture](docs/architecture.md)
- [Module contracts](docs/modules.md)
- [Deployment runbook](docs/runbook.md)
- [Test results](docs/testing.md)
- [Interview guide](docs/interview-guide.md)

## Local checks

From repository top level, with Terraform 1.11+ (<2.0), Python 3.10+ and pip:

```sh
python scripts/prepare.py
python scripts/check.py
```

Checks discover all live roots, validate shared modules and the backend bootstrap, and run mock/unit tests without AWS credentials. Each live root owns its checked-in provider lockfile. Temporary module-test locks come from the first live root; consumers with different provider versions should add corresponding compatibility tests.

## Plan the school environment

Copy the environment's example variable file to `terraform.tfvars` in the same directory. Set the intended AWS account ID and reviewed real inputs. From repository top level:

```sh
terraform -chdir=live/school/interview/ap-southeast-2 init
terraform -chdir=live/school/interview/ap-southeast-2 plan -out=review.tfplan
```

Follow the runbook for backend setup and authenticated planning. Do not apply placeholders. Deployment requires an owned domain/subdomain for the ALB certificate; domain registration is not automatic.

Rebuild the ZIP with `python scripts/package.py`. State, credentials, private variable files, provider caches and saved plans are excluded. The deployment lockfile is included; provider binaries are not.
