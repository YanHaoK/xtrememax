# School / interview / Sydney

This directory is the Terraform deployment root. The repository top level is not deployable.

| Setting | Value |
|---|---|
| Workload | School WordPress |
| Environment | Interview |
| Region | `ap-southeast-2` |
| Account | Required `aws_account_id` input; not selected yet |
| State key | `school/interview/ap-southeast-2/terraform.tfstate` |
| Owner | Assign the real workload team before organizational use |
| DNS | Owned origin hostname required before deployment |
| Lifecycle | No infrastructure applied yet |

Run repository `scripts/prepare.py` first. Its output is referenced by `bootstrap_zip_path`, relative to this directory. Copy the example inputs here, replace account/AMI/image/domain placeholders, and follow [the runbook](../../../../docs/runbook.md).

From repository top level:

```sh
terraform -chdir=live/school/interview/ap-southeast-2 init
terraform -chdir=live/school/interview/ap-southeast-2 validate
terraform -chdir=live/school/interview/ap-southeast-2 plan -out=review.tfplan
```

For remote state, copy `backend.tf.example` to `backend.tf` and `backend.hcl.example` to `backend.hcl` here, fill the real bucket, then initialize with `-backend-config=backend.hcl`. Do not commit credentials or plan/state files.
