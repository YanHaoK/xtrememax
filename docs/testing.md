# Test plan and results

## Evidence rules

Local tests use mock AWS providers and do not create infrastructure. Mock plans demonstrate configuration composition and assertions, not AWS account acceptance or runtime behavior. No authenticated AWS plan, deployment, load test, TLS handshake, failover or restore has been completed for this package.

Local toolchain: Terraform 1.13.5, AWS provider 6.72.0, random provider 3.9.1. Exact provider archive hashes are retained in `.terraform.lock.hcl`. Evidence is in `docs/evidence/`.

## Automated checks

| Check | Expected outcome | Evidence/status |
|---|---|---|
| Terraform formatting | All `.tf` and `.tftest.hcl` files formatted | See final local results below |
| Root, six modules and backend schema validation | Eight configurations validate | `evidence/terraform-checks.txt` |
| Root composition with mocked providers | All module contracts compose | Root Terraform test |
| Invalid image/capacity rejection | Reject moving image tags, capacity above four and invalid account IDs | Three negative environment tests |
| Network topology and cost mode | Two subnets per tier; isolated data routes; no public IPs; one/two NAT selection | Two network tests |
| Security groups | Intended ingress ports and DB source count | Security module test |
| RDS | Private, encrypted, Multi-AZ; backups, managed master secret, secure transport | Database module test |
| Storage | Encrypted EFS, two mount targets, scoped access point, backup enabled | Storage module test |
| Edge | HTTPS ALB/origin, viewer redirect, upload cache boundary | Edge module test |
| Fleet | 1-4 bounds, exact >80/<40 thresholds for 30 minutes, correct scale direction, IMDSv2 | Web module test |
| Initializer logic | First creation, idempotent retry, host replacement, identity rejection, unsupported-operation rejection | Five Python unit tests with AWS/SQL doubles |

The assertions check required behavior; they do not certify every IAM permission or AWS service limit. The checked-in tests can be rerun with `python scripts/check.py` after preparing dependencies.

## Account plan verification - pending

1. Confirm `aws sts get-caller-identity` identifies the intended account and use `ap-southeast-2`.
2. Resolve real AMI and image digest inputs and document the chosen origin hostname.
3. Run `terraform plan -out=review.tfplan` with real providers and authenticated credentials.
4. Confirm 1-4 ASG bounds, two-AZ subnet layout, private DB, intended IAM permissions, HTTPS origin, resource totals and no unexpected replacement/deletion.
5. Save a sanitized textual plan as account evidence. Do not relabel mock plan output as an authenticated plan.

## Live test matrix - all pending

| Test | Method | Pass criteria |
|---|---|---|
| Setup protection | Request the distribution before WordPress installation | 401 without setup credentials; installer reachable only with them |
| Public TLS | Visit HTTP and HTTPS website URLs | HTTP redirects; HTTPS has a valid CloudFront certificate |
| Origin TLS | Check ALB listener and test origin through CloudFront | Valid issued matching origin certificate; no CloudFront 502 TLS errors |
| Origin bypass | Request ALB directly; use another controlled distribution without the verification header | Direct non-CloudFront connection blocked; permitted CloudFront source without header gets 403 |
| Application | Create admin, page and media upload; log in/out | Correct canonical HTTPS URLs, no redirect loop, sessions work |
| Dynamic cache isolation | Use separate authenticated and anonymous sessions | No cached admin/login responses or cross-user content leakage |
| Static cache | Fetch a public upload repeatedly after setup | Repeated responses can be served as CloudFront cache hits; content matches |
| Shared upload durability | Upload, replace an instance, then access via another instance | Upload remains accessible; no dependency on a terminated EBS volume |
| Database permissions | Inspect grants over an authenticated TLS connection | App identity only has listed privileges on `wordpress.*`; other schemas denied |
| DB transport enforcement | Attempt a non-TLS connection in a controlled SSM session | Connection rejected; WordPress's actual connection shows a nonempty `Ssl_cipher` |
| DB peer verification | In a temporary isolated test container, use an invalid CA/hostname | TLS fails rather than silently accepting the wrong identity |
| IAM isolation | From web instance, attempt to read RDS master secret and unrelated secret | AccessDenied; application secret remains readable |
| Metadata isolation | Attempt IMDSv1 on host and metadata access inside application container | IMDSv1 rejected; container cannot retrieve instance role credentials |
| EFS transport/identity | Attempt unencrypted mount or different access point | Access denied; intended TLS/IAM mount works |
| Upload execution | Place a harmless PHP test file in uploads in an isolated lab | Apache refuses execution/access; remove test file afterward |
| Scale out | Sustain >80% average CPU across active ASG instances for at least 30 minutes | Alarm breaches, group grows by one, never exceeds normal bound four |
| Scale in | Sustain <40% average CPU for at least 30 minutes | Alarm breaches, group shrinks by one, not below one |
| Threshold boundaries | Inspect 80%/40% boundary behavior and missing metrics | Exact boundary is non-breaching; missing samples do not trigger scaling |
| Recovery | Terminate one instance in a controlled test | ASG replaces it and new instance becomes healthy; shared files remain |
| DB failover | Trigger a controlled RDS failover | Application reconnects; record actual interruption duration |
| Backups | Restore RDS and EFS to isolated resources | Restored pages/media verified, recovery time and data loss window recorded |
| Teardown | Review destroy plan, deliberately remove lab and inspect billable remnants | Expected resources removed; retained snapshots/backups/backend explicitly accounted for |

CPU tests must drive **group-average** CPU, not just one of multiple instances. For any live result, record date/time, account/region, command or method, expected result, observed result and sanitized evidence. A configured backup or Multi-AZ flag is not a successful restore/failover test.

## Final local results

Verified on 2026-11-05:

- Terraform formatting: passed.
- Terraform validation: all eight configurations passed (root, six modules, state bootstrap).
- Terraform mock plan tests: **11 passed, 0 failed**.
- Python initializer unit tests: **5 passed, 0 failed**.
- Terraform-rendered EC2 user-data: `bash -n` passed with representative Sydney inputs.
- WordPress configuration and health endpoint: both passed PHP syntax lint using locally available PHP 8.2.10. The planned image uses PHP 8.3; lint does not prove container behavior.

The first network test exposed implicit provider defaults; the final configuration explicitly sets private IP assignment and the isolated route list. The final evidence contains the passing rerun. A local Windows provider-installer restriction was worked around by downloading official archives, verifying published checksums and populating the local provider cache; provider schemas and Terraform tests then ran successfully.

The GitHub validation workflow is included but has not run in GitHub Actions. Live and authenticated-plan results remain pending until performed in the user's account.
