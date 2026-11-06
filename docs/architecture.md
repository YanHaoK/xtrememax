# School platform architecture

## Submission scope

This is a plan-only assessment. The origin name is intentionally a placeholder and cannot complete real ACM DNS validation. Multi-AZ RDS demonstrates the chosen availability design and is not intended for deployment on the current AWS Free plan. Account/region are explicit provider inputs; no AWS apply has been executed.

```mermaid
flowchart TB
  U[Visitor] -->|HTTPS; HTTP redirects| C[CloudFront
Temporary setup protection
Dynamic cache disabled]
  C -->|HTTPS + verification header| A[ALB
CloudFront prefix-list SG
Default 403]
  subgraph VPC[Two-AZ Sydney VPC]
    A -->|HTTP 80; SG reference| W[Private EC2 fleet
Min 1 / initial 2 / max 4
Pinned application image]
    W -->|MySQL TLS| D[(Private encrypted RDS MySQL
Multi-AZ, backups)]
    W -->|NFS TLS + IAM| E[(Encrypted EFS uploads
Access point and backups)]
    I[Private initializer Lambda] -->|Verified MySQL TLS| D
    W --> N[NAT per AZ]
    I --> N
  end
  M[Secrets Manager] -->|App secret only| W
  M -->|Administrator + app secret| I
```

## Availability and scaling

The project defines two public, two private application and two isolated data subnets. Each AZ has a NAT gateway by default. RDS uses a standby in another AZ; the web fleet starts at two instances. The required minimum of one still permits reduced web redundancy after scale-in.

ASG-average CPU above 80% for 30 consecutive one-minute periods adds one instance. Average CPU below 40% for the same duration removes one. Comparisons are strict; alarms require 30/30 data points and missing data is not breaching. Detailed monitoring is enabled and simple-scaling cooldown is 300 seconds. Continued alarms can trigger further actions after cooldown. Terraform does not overwrite autoscaler-owned desired capacity after creation.

Launch-template updates trigger rolling refresh with 100% healthy capacity retained and up to 200% during rollout. The instance/vCPU budget must allow surge beyond steady capacity. Initial creation waits for the configured initial number of healthy ALB targets, not merely running instances.

## Application lifecycle

The project supplies a pinned AL2023 AMI and official Apache image digest to the generic fleet. Only uploads use shared EFS. Application code/themes/plugins come from the image; dashboard file edits, file modifications and automatic updates are disabled. Different applications can supply different user-data without modifying the fleet module.

The project initializer creates an application identity with only schema-level privileges, stores a shared password/salts in Secrets Manager, and returns only `ready`. The application role cannot read the administrator secret. Secret contents are fetched on the host into `/run` tmpfs and mounted read-only; they never enter Terraform-managed secret values or user-data. A service restart refreshes the app secret. Coordinated application-password rotation remains an operational task; it is not implemented as an automatic rotation service.

Web startup depends on completed network routes, EFS mount targets, role policies and a successful initializer invocation. The service mounts EFS with TLS/IAM before starting the container, preventing fallback to local uploads. Health checks verify a CA-authenticated MySQL TLS connection and writable shared uploads without requiring the application installer to be completed. These are source-level guarantees and mock checks; actual startup, certificate negotiation and outage behavior remain untested.

## Security boundaries

| Boundary | Control |
|---|---|
| CDN to origin | ALB accepts TCP 443 only from the CloudFront origin-facing managed prefix list; listener also requires a random verification header |
| Initial installer | Project-owned CloudFront Function requires temporary Basic Auth until setup mode is disabled |
| Sessions/cache | Dynamic requests, admin/login, cookies and queries are forwarded without caching; only public uploads use static caching |
| Web access | TCP 80 from ALB SG only; no public instance addresses or SSH ingress |
| DB access | TCP 3306 from web and initializer SGs only; isolated data routing; secure transport enforced |
| Storage | Encrypted EFS with TLS/IAM mount; uploads access point enforces UID/GID 33; execution of PHP-like upload files denied |
| EC2 credentials | IMDSv2 required; metadata response hop limit one; SSM administration |
| IAM | One app secret, scoped filesystem/access-point and logs permissions; administrator-secret access only for initializer; documented wildcard ENI APIs |
| Recovery | Seven-day DB retention, final snapshot, deletion protection, automatic EFS backups |
| State | Separate state bootstrap supports encryption, versioning, HTTPS-only access, blocked public access and S3 native locking |

The ALB-to-EC2 hop remains private HTTP as before; this is not encryption on every hop. HTTPS egress through NAT is port-restricted, not destination-host-restricted. NACLs explicitly allow request ports and ephemeral returns, while SGs enforce workload identity. Default VPC SG rules are removed. See [implementation review](implementation-review.md) for the flow matrix.

Origin/setup secrets are Terraform-generated and present in state. Sensitive output masking does not encrypt state. RDS/app password values are managed at runtime, outside Terraform state. Public upload caching is not designed for confidential student records.

## Limits and future deployment prerequisites

An owned origin hostname, issued certificate, DNS routing, suitable account plan and reviewed fresh plan are prerequisites for deployment. The initializer needs service endpoints through NAT and the instances need HTTPS package/image/CA downloads. Package-install failure before systemd setup still requires diagnosis. Dependency-based health checks can cause replacement churn during a shared database/filesystem outage.

No load, failover, TLS, restore or live security result is claimed. Access/flow-log storage, WAF, Redis, Kubernetes, full releases, rotation automation and additional monitoring services are not added. Existing container/initializer/RDS log exports, metrics and scaling alarms remain. Slow-query export alone does not enable detailed query capture.

## References

- [CloudFront HTTPS origin requirements](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/using-https-cloudfront-to-custom-origin.html)
- [Restrict ALB origins](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/restrict-access-to-load-balancer.html)
- [NACL ephemeral ports](https://docs.aws.amazon.com/vpc/latest/userguide/custom-network-acl.html)
- [RDS Free Tier restrictions](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Welcome.html#Welcome.FreeTier)
