# Preparation, plan and deployment runbook

Run the commands below from repository top level. The application Terraform root is `school-cloud-platform`; shared modules live outside that deployment directory.

## Current assessment choice

This submission is plan-only. Keep the placeholder domain clearly disclosed, retain Multi-AZ RDS, and stop after capturing a reviewed authenticated plan. Do not run the deployment sections below for this submission. Future deployment requires an owned hostname, DNS validation and an AWS account plan that supports the chosen database availability.

## 1. Prepare locally

Use Terraform 1.11+ (<2.0), Python 3.10+ with pip and AWS CLI v2 for account-specific steps. No AWS access is needed for mock validation.

```sh
python scripts/prepare.py
python scripts/check.py
```

`prepare.py` packages the initializer, pinned PyMySQL dependency and AWS RDS CA bundle. The ZIP is necessary because Terraform hashes it while planning. `build/manifest.json` records package and CA checksums. Rebuild deliberately when the initializer or trust bundle changes, and review the resulting plan. Boto3 is supplied by the Lambda Python runtime.

## 2. Authenticate without sharing keys

For a personal account without an existing IAM Identity Center setup, AWS CLI 2.32+ supports `aws login --profile school-interview` using console sign-in and short-lived credentials. Existing Identity Center users should retain their `aws sso login` workflow. The commands below illustrate that existing SSO case; do not create an SSO setup merely to use this repository.

Use your organization's IAM Identity Center/SSO profile or an equivalent short-lived assumed role. Authenticate locally; never paste access keys or session tokens into chat, Terraform variables or source files.

```sh
aws configure sso --profile school-interview
aws sso login --profile school-interview
aws sts get-caller-identity --profile school-interview
```

SSO configuration requires an existing Identity Center setup; an individual account without it should use its approved temporary-credential workflow. Do not use the AWS account root user. The workload IAM policies in this project are distinct from the human/CI Terraform execution role.

For PowerShell:

```powershell
$env:AWS_PROFILE = 'school-interview'
$env:AWS_REGION = 'ap-southeast-2'
```

The first account check is read-only. Confirm the account and Sydney region before running any mutation. A real plan needs authentication and access to the CloudFront managed policies, EC2 managed prefix lists and any resources already in state. A deployment role additionally needs the create/update APIs and narrowly scoped `iam:PassRole` for the resources in the plan; this repository does not attach AdministratorAccess or invent an untested universal execution policy.

## 3. Resolve and review pinned inputs

```sh
python scripts/resolve_inputs.py --region ap-southeast-2 --profile school-interview
```

This reads the current AL2023 x86_64 AMI from AWS's public SSM parameter and resolves the official WordPress Apache image to a Linux-amd64-capable manifest digest. It does not create resources. Review the selected versions, then copy the returned values into `terraform.tfvars` in the deployment directory based on its `terraform.tfvars.example`. The resolver uses a moving image tag only to discover a digest; Terraform always receives the immutable digest. Record the tag, WordPress version and resolution date in release notes, and scan before a production release.

Set:

- `aws_account_id` to the intended account returned by STS. The provider rejects credentials for other accounts.

- `region = "ap-southeast-2"` and two distinct available Sydney AZ names.
- The resolved `ami_id` and `wordpress_image`.
- `origin_domain_name` to a hostname under a domain you control before deployment. A placeholder is acceptable for a plan-only design, but cannot validate a real certificate.
- `hosted_zone_id` to an existing public Route 53 zone if available; otherwise leave null and follow the external DNS procedure below.
- Owner tags and the selected availability/cost profile.

Never submit the example zero-filled AMI/digest as if they were a verified real plan. The default AMI is a base OS image; WordPress is installed as the pinned container at boot. Boot needs outbound HTTPS and a reachable image registry. A future image-baking pipeline can remove package installation from startup.

## 4. State management

For a plan-only exercise, local state is sufficient until a backend is available. Local state and saved plans must still be protected because origin/setup secrets can appear in them.

For managed infrastructure, use an existing secure remote backend or provision `bootstrap/state` separately after reviewing its own plan. The state bucket costs money when used and should have an independent owner and retention policy.

```sh
terraform -chdir=bootstrap/state init
terraform -chdir=bootstrap/state plan -var='bucket_name=YOUR-UNIQUE-STATE-BUCKET' -var='aws_account_id=YOUR-12-DIGIT-ACCOUNT' -out=backend.tfplan
# Review before deliberately applying this backend plan.
terraform -chdir=bootstrap/state apply backend.tfplan
```

Inside the deployment directory, copy `backend.tf.example` to `backend.tf`, and `backend.hcl.example` to `backend.hcl`; fill in the real bucket. Use a different key for each workload/environment/region and separate credentials/accounts where possible.

```sh
terraform -chdir=school-cloud-platform init -backend-config=backend.hcl -migrate-state
```

`use_lockfile=true` uses native S3 locking. The execution identity needs state-object read/write and lock-object read/write/delete, plus suitable bucket listing permissions. Versioning enables rollback; it is not a substitute for access controls. Do not delete or casually migrate the bootstrap root's own state.

## 5. Capture an authenticated plan

```sh
terraform -chdir=school-cloud-platform init
terraform -chdir=school-cloud-platform fmt -check -recursive
terraform -chdir=school-cloud-platform validate
terraform -chdir=school-cloud-platform plan -out=review.tfplan
terraform -chdir=school-cloud-platform show -no-color review.tfplan
```

Review every resource, replacement, IAM policy and cost-bearing service. A successful real plan is valid evidence for the brief's plan-only option. It does not prove service availability, certificate issuance, EC2 startup or database initialization. A failed plan is not success evidence; fix and rerun it.

Record a sanitized textual plan and tool versions in the submission. Keep the binary plan private: sensitive values can be recoverable even where terminal output masks them. Do not include `terraform.tfstate`, `.terraform/`, personal `.tfvars`, credential files or unreviewed logs in the submission ZIP.

## 6. DNS and deployment prerequisites

**Route 53-managed DNS:** supply the existing public zone ID. Terraform creates ACM validation records and the origin alias, waits for validation, then configures HTTPS. The registered domain must already delegate to that hosted zone; merely creating a hosted zone is not sufficient.

**External DNS:** certificate records cannot be known until AWS creates the certificate. For this bootstrap-only case, a deliberate targeted apply can create the certificate first:

```sh
terraform -chdir=school-cloud-platform apply -target=aws_acm_certificate.origin
```

Review that targeted plan first. Locate its certificate ARN in the ACM console (Sydney), publish the supplied DNS validation CNAME in your DNS provider, and wait for `Issued`. Then use a full plan/apply. During that apply, the ALB is created; publish `origin_domain_name` as a CNAME to its AWS DNS name before testing CloudFront. An ACM certificate being issued does not itself create the origin's DNS record. Targeting is an exception for external validation, not the normal deployment workflow.

A domain is unnecessary for authoring/mocked tests. It is necessary to complete this live HTTPS ALB origin design unless you already have access to a suitable subdomain and its DNS.

## 7. Deliberate live deployment and initial installation

After reviewing costs, account/region, inputs, DNS and a fresh full plan, the operator may apply that reviewed plan. No apply has been run as part of preparing this package.

The project-owned setup gate stays enabled. Retrieve its local output only when ready to initialize WordPress:

```sh
terraform -chdir=school-cloud-platform output site_url
terraform -chdir=school-cloud-platform output -raw setup_password
```

Open the site using Basic Auth username `setup` and that password, then create the WordPress administrator with a unique password. Use the installer in one browser only. Verify login, HTTPS redirects and basic rendering. Set `setup_mode=false`, generate a new full plan, review it and apply to make the site public. The setup password is not the WordPress administrator password.

If health checks fail, inspect `cloud-init-output.log` and `journalctl -u wordpress` through SSM, container logs in CloudWatch, target health reasons, initializer logs, and DNS/certificate state. Do not print secret files into logs or screenshots. The Lambda initializer is idempotent; an interrupted apply can rerun it without generating a new password if the secret already exists.

## 8. Changes, recovery and teardown

- Run checks and review a plan for every change. Use a new image digest for code updates; let instance refresh roll out replacements. Do not use dashboard plugin updates or edit running containers.
- To rotate application credentials, coordinate the MySQL password and Secrets Manager value, then restart or replace the fleet in stages. The initializer preserves existing credentials and salts on ordinary retries; it is not a rotation service.
- Test RDS point-in-time restore and EFS recovery in isolated resources, record results, and only then claim restoration readiness. Recreating infrastructure is not restoring data.
- To remove a lab, set `deletion_protection=false`, review/apply that change, then review `terraform plan -destroy` before `terraform destroy`. RDS takes a final snapshot; retained snapshots, EFS recovery points, logs, secrets in recovery and the backend can continue to incur charges. Review them deliberately; the protected backend should not be destroyed with the app.
- Do not deploy real student personal data in this exercise. Private document delivery would need a different cache/authentication design.

## Shared-module refactor

Do not reuse saved plans from the previous module layout. Read `docs/refactoring.md`, initialize again, validate, then generate a new full plan against the existing backend. Application templates are in `school-cloud-platform/templates/` and the initializer source is in `school-cloud-platform/bootstrap/database/`. To reuse the library for a different application, start with `examples/http-service/`, not a copy of the school database or bootstrap code.
