# Architecture and security report

## Scope and interpretation

The exercise describes a two-tier application and later requests a three-tier architecture. This implementation treats WordPress and MySQL as the two application tiers, with three network tiers: public ingress, private application and isolated data. All named services in the brief are included.

The deployable root lives under `live/school/interview/ap-southeast-2`; reusable modules are under `modules/`. An explicit expected-account input constrains the provider to the intended AWS account.

The deployment targets Sydney (`ap-southeast-2`). CloudFront is global. The regional ALB certificate is created in Sydney; the public site uses CloudFront's default HTTPS hostname and certificate. No custom viewer certificate in `us-east-1` is required in this design.

## System diagram

```mermaid
flowchart TB
    User[Website visitor] -->|HTTPS; HTTP redirects| CF[CloudFront\nSetup authentication gate\nCache public uploads only]
    CF -->|HTTPS + origin verification header| ALB
    subgraph VPC[Two-AZ VPC - Sydney]
      subgraph Public[Public subnets - AZ A and AZ B]
        ALB[Application Load Balancer\nHTTPS listener; default deny]
        NAT[NAT gateway per AZ]
      end
      subgraph App[Private application subnets - AZ A and AZ B]
        ASG[EC2 Auto Scaling group\nMin 1 / initial 2 / max 4\nPinned WordPress container]
        Init[Private database initializer Lambda]
      end
      subgraph Data[Isolated data subnets - AZ A and AZ B]
        RDS[(RDS MySQL 8.4\nMulti-AZ, encrypted, backups)]
        EFS[(EFS uploads\nEncrypted, TLS + IAM access point)]
      end
      ALB -->|HTTP 80; SG reference| ASG
      ASG -->|MySQL TLS 3306| RDS
      ASG -->|NFS over TLS 2049| EFS
      Init -->|Verified MySQL TLS| RDS
      ASG -->|Outbound HTTPS| NAT
      Init -->|Outbound HTTPS| NAT
    end
    Secrets[Secrets Manager] -->|Application secret only| ASG
    Secrets -->|Master and application secrets| Init
    ASG --> Logs[CloudWatch logs and CPU alarms]
    Logs -->|30 of 30 one-minute breaches| ASG
```

The ALB-to-EC2 hop is HTTP inside private subnets, restricted by security-group references. Viewer-to-CloudFront and CloudFront-to-ALB are HTTPS, satisfying the explicit brief. This is not a claim of encryption on every hop. An organization requiring east-west TLS should add server certificates, certificate rotation and an HTTPS target group as a separate change.

## Availability and scaling

- Each subnet tier spans two AZs. The default creates one NAT gateway per AZ, two web instances and a Multi-AZ RDS instance.
- The ASG's required minimum is one and maximum is four. Initial capacity two provides active web capacity across AZs, but the minimum of one allows scale-in to remove that redundancy. This trade-off is explicit rather than overstating high availability.
- Scale out adds one instance when **ASG average CPU is strictly greater than 80% for 30 one-minute evaluation periods**. Scale in removes one when average CPU is **strictly less than 40%** for the same duration. Detailed EC2 monitoring supports these periods.
- Alarms require 30 of 30 breaching data points; missing points are not treated as breaches. CloudWatch's evaluation and metric delivery can delay the action beyond exactly 30 wall-clock minutes.
- Simple scaling has a 300-second cooldown. Continued alarm conditions may produce additional actions after cooldown; 30 minutes is the sustained-trigger window, not a mandatory interval between every action.
- Desired capacity is ignored by Terraform after creation so later applies do not fight the autoscaler. Launch template version changes trigger rolling refreshes with healthy capacity retained and automatic rollback enabled.
- Refresh surge can temporarily exceed the normal desired fleet size and potentially the configured ASG maximum under AWS instance-refresh semantics. The steady-state autoscaling range remains 1-4; budget and instance quotas must allow refresh headroom.

## WordPress lifecycle and storage

An x86_64 AL2023 AMI is pinned as an input. EC2 runs the official Apache WordPress container pinned by image digest. This interprets "WordPress image" as a container image on EC2, not a third-party Marketplace AMI; confirm if the assessor intended an AMI specifically.

Only uploads are shared through EFS. Application code, themes and plugins come from the pinned image. In-dashboard file edits, plugin installation and automatic updates are disabled so two instances cannot silently diverge. For custom themes/plugins, build a derived image and extend the input allow-list to your trusted ECR repository; do not edit instances manually.

The EFS access point restricts the mounted directory and enforces UID/GID 33. Instance IAM permits mount/write through that access point only; the filesystem denies non-TLS access. EFS automatic backups are enabled. PHP-like files in uploads are denied by Apache, and directory indexes and overrides are disabled there.

All instances use the same WordPress salts, canonical URL and application credentials. Runtime secrets are fetched on the host into `/run` (tmpfs), mounted read-only into the container and never inserted into user-data or Terraform-managed secret values. A service restart retrieves the latest secret. Application credential rotation requires a coordinated database/secret update and fleet restart; automatic application-secret rotation is not implemented.

The health endpoint checks a TLS-authenticated DB connection and writable upload directory without requiring an installed WordPress schema. Therefore ASG startup does not depend on completing the installer. In production, separately monitor shared dependencies: using them in fleet health can cause replacement churn during a database or EFS outage.

## Security controls

| Boundary | Implementation |
|---|---|
| Public origin access | ALB ingress accepts TCP 443 from the AWS CloudFront origin-facing managed prefix list only. The HTTPS listener forwards only with a random origin verification header; all other requests receive 403. |
| Uninitialized website | A default-enabled CloudFront Function requires temporary Basic Auth before any request reaches the site. Remove this gate only after creating the WordPress administrator. |
| Sessions and cache | Dynamic pages, login, admin, cookies and query strings are forwarded without caching. Only public uploads use the optimized cache policy. This is not appropriate for confidential student files. |
| Application ingress | TCP 80 only from the ALB security group. No SSH or public instance IPs. Administrative access uses SSM. |
| Database ingress | TCP 3306 only from the web and initializer security groups. No default internet route in data subnets and no public RDS endpoint. |
| Database privileges | RDS manages its administrator secret. A private, idempotent initializer creates `wordpress_app`, grants only schema-level WordPress privileges and requires SSL. Web instances cannot read the administrator secret. |
| Transport and storage | HTTPS for viewer/origin, MySQL secure transport enforced, RDS CA trust configured in PHP and initializer, EFS TLS required, encrypted EBS/RDS/EFS, S3 state encryption. |
| EC2 credentials | IMDSv2 required with response hop limit one. Host bootstrap can retrieve role credentials; bridged application containers cannot use the metadata endpoint. |
| IAM | Application secret and log/EFS permissions are resource-scoped. SSM uses its standard managed instance policy. Lambda ENI operations need some wildcard resources; this exception is documented in code. No administrator policy is attached to workloads. |
| NACLs | Public, application and data subnet ACLs explicitly allow workload ports and ephemeral return paths. Data outbound is limited to ephemeral TCP toward app CIDRs. SGs supply the finer source/destination identity restrictions. |
| Outbound | App and initializer allow HTTPS through NAT for AWS APIs, image/package downloads and CA retrieval. This is port-restricted, not hostname-restricted egress; endpoint policies or an egress proxy would tighten it further. |
| Recovery | Seven-day RDS backups, final snapshot on destroy, EFS automatic backups and deletion protection on RDS/ALB. Restore exercises remain required. |

Origin verification and setup passwords are Terraform-generated and **are in state**. Sensitive output masking is not encryption. Restrict state and saved-plan access accordingly. RDS/application passwords are not written into Terraform state by this implementation.

## Operations, costs and limits

The separate state bootstrap supports S3 versioning, encryption, blocked public access, HTTPS-only access and native S3 locking. Use separate state keys and preferably separate accounts per environment. The backend bucket has an independent lifecycle and is protected from destruction.

NAT gateways, ALB, EC2, Multi-AZ RDS, EFS, backups and logs incur charges when deployed. This project does not assume free-tier eligibility. `single_nat_gateway=true`, `db_multi_az=false`, and `desired_capacity=1` provide a cheaper lab profile with explicitly reduced availability. Obtain a regional estimate before applying.

Container logs, initializer logs, RDS error/slow-query exports, ASG metrics and CPU alarms are configured. ALB/CloudFront access-log storage, VPC Flow Logs, WAF rules, alert destinations, backup retention customization, continuous vulnerability scanning and a full release pipeline remain production extensions, not completed features. Slow-query export alone does not enable detailed MySQL slow-query capture.

This is an interview-sized reusable foundation, not a claim of production certification. No runtime, TLS handshake, failover, load or restoration results are claimed before live testing.

## Primary references

- [AWS: CloudFront HTTPS to custom origins](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/using-https-cloudfront-to-custom-origin.html)
- [AWS: Restrict access to ALB origins](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/restrict-access-to-load-balancer.html)
- [AWS: WordPress shared storage](https://docs.aws.amazon.com/whitepapers/latest/best-practices-wordpress/shared-storage-amazon-s3-and-amazon-efs.html)
- [AWS: Scaling policies](https://docs.aws.amazon.com/autoscaling/ec2/userguide/as-scaling-simple-step.html)
- [AWS: CloudWatch alarm evaluation](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/alarm-evaluation.html)
- [AWS: RDS MySQL supported versions](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/MySQL.Concepts.VersionMgmt.html)
- [HashiCorp: Lambda invocation lifecycle](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lambda_invocation)
- [Docker official WordPress entrypoint source](https://github.com/docker-library/wordpress/blob/master/docker-entrypoint.sh)
