# Explaining the design in an interview

Use these as discussion prompts, not claims about tests you have not run.

## Why modules instead of one large configuration?

"I grouped resources by a capability and lifecycle: networking, security relationships, database, shared storage, edge delivery and the web fleet. The live environment root only wires inputs and outputs. It sits in a dedicated workload/environment/region directory, separate from shared modules. This makes changes easier to review and allows the same components to be used in another environment without copying resource definitions. I avoided a separate module for every resource because that would add indirection without a useful abstraction."

Be ready to trace one dependency: the network exports private subnet IDs; the web module receives them; the web ASG attaches instances to the target group exported by edge. The generic RDS module exports a private endpoint and managed administrator-secret ARN. The project initializer consumes those; the application receives only the separately scoped application secret.

## How is state managed?

Explain that a module does not create an independent state boundary. One root state is used per environment. S3 state uses versioning, encryption, restricted access and a lock file. The backend has its own lifecycle so deleting the app cannot delete its state. Describe how you would review a plan, coordinate changes and recover a previous state version rather than edit state by hand.

## Why not target tracking at 80%?

Target tracking tries to maintain a target utilization; it does not directly express the two different thresholds and 30-minute sustained windows in the brief. Two CloudWatch alarms with simple scaling policies directly express the requested behavior. Explain 60-second periods, 30/30 samples, average CPU, strict comparisons, missing-data behavior and cooldown.

## Is minimum one highly available?

The infrastructure spans two AZs and initially runs two servers, but a minimum of one permits a single active server after scale-in. The requirement and full web redundancy conflict at that point. Explain this candidly; a production availability target may justify changing the minimum to two with stakeholder agreement.

## Why EFS when RDS already stores WordPress data?

RDS stores posts, users and application metadata. Media uploads are files. Local EBS alone would make uploads disappear or become inconsistent across replacement/scaled instances. EFS shares uploads; image-based code keeps plugins/themes consistent. Public upload caching is intentional and must not be used for confidential documents.

## Why a separate database initializer?

Terraform provisions infrastructure, but MySQL user creation is a database operation. A narrow project-owned private initializer bridges that boundary and stores credentials without putting password values into Terraform. EC2 receives only the application secret, not the master secret. A mature organization could replace this function with its existing database migration/provisioning pipeline. Discuss its retry behavior and why password rotation is a separate operational concern.

## What does least privilege mean here?

Explain both network and identity layers: SG-to-SG rules, private subnets, schema-scoped DB grants, one-secret access, EFS access-point conditions, and explicit ENI permission exceptions. Also state the limits: outbound HTTPS still reaches the internet, SSM uses a managed policy, and the Terraform executor needs a separately designed deployment role.

## Why both the CloudFront prefix list and a secret header?

The prefix list restricts the source network to CloudFront, but it does not distinguish your distribution from someone else's. The ALB header check adds that distinction. Origin secrets are in Terraform state and must be protected and rotated if exposed.

## What did you actually test?

Point to the captured evidence. Local validate/mock/unit checks are distinct from an authenticated plan and distinct again from live deployment tests. Explain how you would prove TLS, cache isolation, scaling, restore and failure recovery; do not imply these have passed until the evidence exists.

## What would you improve next?

Prioritize according to requirements: baked and scanned application images, automated releases, explicit alert routing, request/flow logs, a tested secret-rotation procedure, restore drills, tighter egress, WAF rules and confidential-content authorization if needed. Explain the costs and operational ownership rather than claiming every extra service is automatically necessary.

## How do you prove reuse?

Show `examples/http-service/`: it consumes the same ALB, SG and fleet modules, supplies its own startup script and `/ready` endpoint, and chooses different scaling policies. The RDS contract test uses PostgreSQL and a different schema. Both avoid editing shared module internals. Explain why application IAM, traffic topology, DNS and the initializer are project-owned.
