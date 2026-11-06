# Working across teams

## Ownership and layout

| Area | Intended owner | Responsibility |
|---|---|---|
| `modules/` | Platform maintainers and service specialists | Stable contracts, security defaults, compatibility tests and migration notes |
| `school-cloud-platform/` | Workload-owning team | Account/region, deployment inputs, state and operational evidence |
| `bootstrap/state/` | State-backend owners | Access, locking, recovery and retention independently from workloads |
| `scripts/`, `.github/` | Repository maintainers | Reproducible validation and tooling |

These are responsibilities, not claims about existing organizational groups. Map them to real GitHub teams before enabling enforcement. `.github/CODEOWNERS.example` is a template, not an active access configuration. Protect the default branch and require validation and appropriate owner reviews in the hosting service.

## Add another deployment

1. Keep this workload in `school-cloud-platform/`. If another workload is added, give it a descriptive sibling deployment folder and register it in `scripts/check.py`; do not introduce extra directory layers by default.
2. Configure its account guard, regional provider, naming prefix, CIDR, AZs and inputs. Do not commit personal credentials profiles.
3. Use an independent backend key such as `<workload>/<environment>/<region>/terraform.tfstate`, and appropriate account/role/bucket-prefix access controls. A different key alone is not an authorization boundary.
4. Commit its lockfile, non-secret example inputs, owner/runbook README and composition tests. Keep real `.tfvars`, backend connection details and state out of the repository.
5. Run all checks and review the environment's full plan with its owning team. Shared-module changes must be tested against the school root and the independent HTTP example.

Use separate AWS accounts/roles where organizational environment boundaries require them. Terraform CLI workspace names do not replace account isolation or team authorization. Backend configuration belongs to the deployment root, never the shared module.

## Shared-module changes

- Keep module inputs typed and described; outputs are contracts. Changes to defaults, inputs/outputs, resource addresses or replacement behavior require migration notes.
- Repository-local source paths mean one Git commit pins the modules used by a deployment. Promote reviewed commits; environments do not independently pin local modules. Teams needing independent release cadences should use versioned registry modules or immutable Git-tag references.
- Use `moved` blocks for resource-address refactors when resources already exist. Review replacement/deletion actions explicitly. Moving a configuration directory does not migrate state automatically.
- Boundaries should represent capabilities, ownership or lifecycles rather than wrapping every resource.

## State and deployment

Use remote state with locking for concurrent work. Keep backend ownership separate from application teardown. Workload credentials should only access their intended account and state prefix. CI deployment credentials should use an approved OIDC-assumed role. This repository includes credential-free validation, not an unconfigured auto-deploy job.

For each release: run checks, capture account/region and commit, generate a fresh plan, review it, and apply that same plan. Protect saved plans as sensitive artifacts. Record actual runtime checks and recovery evidence without exposing secrets.

## This layout migration

The deployment root moved from `live/school/interview/ap-southeast-2/` to `school-cloud-platform/`. Module names, resource addresses and the configured backend key were preserved. No AWS state existed, so no state migration was required. For an existing deployment, retain its current backend/key and verify a no-unintended-change plan; never initialize an empty backend and assume it will adopt resources. Generate a fresh plan from the new folder before applying.

## Application boundary

Shared modules must contain no application code, schema/user names, upload paths, health scripts or assessment thresholds. Application-specific infrastructure is allowed directly in `school-cloud-platform/`; do not add framework parameters for one-off policies or initialization. Before merging a shared-module change, run all module contracts plus both consumer tests and inspect migration implications.
