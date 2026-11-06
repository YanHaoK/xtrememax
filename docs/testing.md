# Validation, regression tests and evidence

## Evidence scope

The refactor has not been applied. Mock plans prove configuration composition and assertions, not account authorization or runtime behavior. A prior user-generated authenticated plan is retained as a historical snapshot in `evidence/authenticated-plan-review.md`; it must not be reused after this refactor.

A new authenticated plan could not be run in this execution session: the local AWS CLI returns `The config profile (school-interview) could not be found`. The user's IDE profile is separate. The user can refresh evidence from repository top level:

```powershell
terraform -chdir=school-cloud-platform init
terraform -chdir=school-cloud-platform validate
terraform -chdir=school-cloud-platform plan '-out=review.tfplan'
python scripts/record_plan_evidence.py
```

The origin remains an explicitly documented placeholder for the plan-only submission. Multi-AZ RDS is intentional for the availability design and requires a suitable account plan if deployed. Stop after planning for the assessment.

## Verified local results

Checked on 2026-11-05 with Terraform 1.13.5, AWS provider 6.72.0 and random provider 3.9.1:

| Check | Actual result | Evidence |
|---|---|---|
| Formatting | Recursive format and format-check passed | Repository check run |
| Initialization and schema validation | **10 configurations valid**: school, HTTP example, seven modules and state bootstrap | `evidence/terraform-checks.txt` |
| Terraform mock plan tests | **15 passed, 0 failed** | Same evidence file |
| Python initializer tests | **5 passed, 0 failed** with AWS/SQL doubles | `evidence/python-tests.txt` |
| Application boundary | No prohibited application identifiers or provider configuration in shared modules | `evidence/static-audit.txt` |
| Application artifact preservation | Four templates and initializer retain original bytes after relocation | Same audit |
| IAM preservation | Translated project IAM resources match prior source after formatting; action/resource scopes not broadened | Same audit |
| Shell/PHP syntax | Rendered project user-data and HTTP startup pass `bash -n`; both PHP files pass lint | `evidence/runtime-syntax.txt` |
| Resource inventory | **79 managed resources before and after**, with complete inspected address mapping | `evidence/refactor-inventory.md` |

PHP lint used locally available PHP 8.2.10; the image uses PHP 8.3 and was not run. The local Windows provider-installer restrictions were handled using checksum-verified official archives and a filesystem mirror. Lockfiles retain exact provider versions/checksums. GitHub Actions was updated through the common check script, but no hosted Actions run is claimed.

## Regression coverage

- School root: composition; invalid image, capacity and account rejection; exact min/max 1-4, strict >80/<40 CPU thresholds, 30/30 one-minute periods, signed adjustments and healthy-target wait; explicit service ports/prefix-list source.
- School NACLs: ALB HTTP, NAT/HTTPS, MySQL, NFS and ephemeral request/return paths in both AZs, plus rejection of broad app/data exposure.
- Network module: consumer-defined layout, isolated routes, no automatic public IPs and optional NAT routing.
- Security-group module: caller port/CIDR/prefix-list selectors and rejection of ambiguous multiple-source rules.
- RDS module: a PostgreSQL consumer with another schema/identity, private encryption, managed credentials, Multi-AZ and recovery safeguards.
- EFS module: another path/POSIX identity, two mount targets, encryption and default TLS denial. The test supplies a known fixture ARN during the plan so the policy can be inspected.
- ALB/CDN modules: arbitrary application health path/port, HTTPS/default rejection, HTTPS origin and caller-owned cache paths.
- Fleet module: different capacity/CPU adjustments and periods, optional ELB wait, IMDSv2 and metadata isolation.
- Independent example: same shared modules, generic HTTP startup, `/ready`, 1-3 bounds and 65%/25% CPU policies without application secrets or database/filesystem dependencies.
- Initializer Python: first creation, retry stability, host replacement, invalid identity and unsupported operation.

These are consumer and library contracts, not live packet or database tests. `python scripts/check.py` runs the actual suite without AWS credentials after preparing the initializer.

## Inventory and migration comparison

`evidence/refactor-inventory.md` compares the old authenticated plan with the refactored school mock plan by address mapping, resource type and 116 selected known attributes. Sixty managed addresses move and nineteen retain their paths. Every old managed address has exactly one new counterpart and the resource-type counts match. The known selected-field difference is the initial healthy-ALB-target requirement (the old plan predates that improvement).

The prior Single-AZ plan versus the current Multi-AZ choice, tags/metadata improvements and changed source addresses are intentional. Mock fixtures and unknown IDs/ARNs/policies cannot establish value equality. Read `refactoring.md` before reusing the mappings with real state; a fresh state-aware authenticated plan is required to assess replacements.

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
