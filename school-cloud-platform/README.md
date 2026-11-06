# School Cloud Platform

Project-specific composition of the shared infrastructure library. Target: Sydney (`ap-southeast-2`), assessment environment, plan-only. Multi-AZ RDS remains enabled and the origin hostname remains a documented placeholder.

Networking, security rules, RDS consumption and initializer, EFS uploads, edge behavior, compute startup and IAM are organized in their matching `.tf` files. All startup/PHP/Apache files live in `templates/`; the application initializer lives in `bootstrap/database/`. `moved.tf` records verified pre-refactor addresses.

From repository top level:

```powershell
python scripts/prepare.py
terraform -chdir=school-cloud-platform init
terraform -chdir=school-cloud-platform validate
terraform -chdir=school-cloud-platform plan '-out=review.tfplan'
python scripts/record_plan_evidence.py
```

The ignored `terraform.tfvars` contains actual account/AMI/image inputs. The example contains fixtures. Provider account guarding and existing backend examples remain. Do not apply the placeholder domain or assume the current Free account supports Multi-AZ RDS. Future deployment needs a reviewed authenticated plan, real DNS/certificate validation, suitable account features and runtime tests.

See [runbook](../docs/runbook.md), [module contracts](../docs/modules.md) and [refactoring/migration](../docs/refactoring.md). Keep the backend key unchanged when moving an existing deployment between source layouts.
