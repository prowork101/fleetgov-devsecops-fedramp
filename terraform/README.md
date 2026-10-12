# FleetGov Terraform infrastructure

Reusable Terraform modules for **dev**, **test**, and **prod** AWS environments. This is a demonstration scaffold, **not** a production-ready federal compliant deployment. No infrastructure has been deployed or validated against a live AWS account.

## Layout
- `bootstrap/`: create versioned, private S3 remote-state bucket (one-time, local state must be secured)
- `modules/network`: VPC, public subnets, IGW, routes
- `modules/security`: ALB and ECS security groups
- `modules/compute`: ECR, ECS cluster/task/service, ALB, CloudWatch logs, IAM execution/task roles
- `modules/monitoring`: optional account-wide GuardDuty detector
- `environments/dev|test|prod`: isolated configuration and S3 state keys

## Recommended first run (PowerShell)
1. `cd terraform\bootstrap` (if copied into the FleetGov repository under `terraform/`)
2. `terraform init`; `terraform apply -var='state_bucket_name=YOUR-GLOBALLY-UNIQUE-BUCKET'`
3. `cd ..\environments\dev`
4. Copy `backend.hcl.example` to `backend.hcl`, replacing bucket name.
5. `terraform init -backend-config=backend.hcl`
6. `terraform fmt -recursive`; `terraform validate`; `terraform plan -out=tfplan`
7. Inspect costs and resources **before** any `terraform apply tfplan`.

For test/prod repeat with each environment's backend key. Never share Terraform state or `.tfplan` publicly. AWS credentials should come from your normal AWS profile or short-lived federation, not hardcoded files.

## Important caveats
- `create_service=false` is deliberate: build and push the application image to ECR first, then set it to `true` with `desired_count >= 1`.
- **ALB, ECS Fargate, CloudWatch, GuardDuty and network traffic can incur AWS charges**. `desired_count=0` does not eliminate ALB costs. Destroy test resources promptly when finished.
- Current public subnets + public task IPs and HTTP listener are **demo-only**. Before real production, use private subnets, controlled egress/VPC endpoints, TLS with ACM, HTTPS-only ALB, WAF, restricted ingress, secrets management, audit logs, encryption policies, and deployment rollback controls.
- This starter deliberately does not claim to implement full FIPS 199/200, FISMA, FedRAMP, NIST RMF, or SOC 2 compliance. Categorization, authorization, evidence, and controls require separate work.
- GuardDuty detector is **account/region scoped**, not environment-scoped; enable it in only one environment (prod defaults true). ECS Runtime Monitoring requires additional configuration and verification; a detector alone is insufficient.
- The `test` environment is intended to be short-lived. Implement a CI cleanup job and AWS-side TTL failsafe before automated ephemeral tests.
- Terraform `use_lockfile` requires a recent Terraform release; update your pinned Terraform version and CI image accordingly. If using Terraform 1.9, remove `use_lockfile` and configure compatible locking before shared use.
- Review names/permissions and run `terraform validate` locally. No live deployment or plan has been executed here.
