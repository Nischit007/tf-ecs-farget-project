# CODEX.md: Terraform 3-Tier App on AWS

You are building a production-style 3-tier app (frontend, Spring Boot backend, PostgreSQL) on AWS using only Terraform with reusable child modules. The owner is learning Terraform by reading and running your code, so keep it clean, idiomatic, and well commented.

## Hard rules

- Only write and validate code. NEVER run `terraform apply` or `terraform destroy`, and never create real AWS resources.
- `terraform init -backend=false` is allowed for validation. Do not configure real credentials.
- Terraform >= 1.6, AWS provider ~> 5.x, pinned in `versions.tf`.
- No hardcoded secrets or account IDs. Region is a variable (default `ap-south-1`).
- Every module has `main.tf`, `variables.tf`, `outputs.tf`. Every variable and output has `description` and `type` (outputs: `description`).
- Add a short comment above each resource explaining WHY it exists, not just what it is.
- Common tags via `locals` plus provider `default_tags`. Use `for_each` for subnets and `count` for optional resources. Use data sources for AZs and caller identity.
- After each step, run `terraform fmt -recursive` and `terraform validate` (in `envs/dev` once wired, or in the module via a temporary root if needed). Fix all errors.
- Do not delete the temporary validation files you create unless they are gitignored. Add a `.gitignore` for `.terraform/`, `*.tfstate*`, and `*.tfvars` secrets (the committed `dev.tfvars` and `prod.tfvars` contain no secrets, so keep them tracked).

## Architecture

```
Internet
   |
[ ALB ]  (public subnets)
   |  /  -> frontend       /api/* -> backend
   v
[ ECS Fargate: frontend + backend ]  (private subnets)
   |                         |
   |                         +--> S3 (via VPC Gateway Endpoint, task role)
   v
[ RDS PostgreSQL ]  (private subnets, SG allows backend only)
```

- Private subnets get outbound access through a NAT Gateway placed in a public subnet.
- CloudWatch collects container logs, ALB/ECS/RDS metrics, and alarms, which notify an SNS topic (email).

## Folder structure

```
terraform/
├── modules/
│   ├── vpc/
│   ├── security/
│   ├── alb/
│   ├── ecs/
│   ├── rds/
│   ├── s3/
│   └── monitoring/
├── envs/
│   ├── dev/   (main.tf, variables.tf, outputs.tf, backend.tf, dev.tfvars)
│   └── prod/  (same files, prod.tfvars)
├── .github/workflows/terraform.yml
├── .gitignore
└── README.md
```

## Modules

### 1. `vpc`
- VPC, public and private subnets (`for_each` over AZs), IGW, NAT Gateway(s), public/private route tables, S3 Gateway Endpoint.
- Variable `nat_gateway_count` (dev = 1, prod = one per AZ).
- Outputs: `vpc_id`, `public_subnet_ids`, `private_subnet_ids`.

### 2. `security`
- Security groups for ALB, frontend, backend, RDS. A separate module avoids a circular dependency between `ecs` and `rds`.
- ALB SG: allow 80/443 from the internet.
- Frontend and backend SGs: allow traffic only from the ALB SG.
- RDS SG: allow 5432 only from the backend SG.
- Outputs: `alb_sg_id`, `frontend_sg_id`, `backend_sg_id`, `rds_sg_id`.

### 3. `rds`
- DB subnet group, PostgreSQL instance with `publicly_accessible = false` and `manage_master_user_password = true` (Secrets Manager).
- Instance class as a variable (dev = `db.t4g.micro`).
- `prevent_destroy` handled sensibly (note that Terraform lifecycle blocks cannot take variables, so explain the choice in a comment).
- Optional `postgresql` log export to CloudWatch (variable-controlled).
- Outputs: `db_endpoint`, `db_secret_arn`, `db_instance_identifier`.

### 4. `s3`
- App bucket, full public access block, IAM policy that grants access to the backend task role only.
- Outputs: `bucket_arn`, `bucket_name`.

### 5. `alb`
- ALB, listeners, frontend and backend target groups (`ip` target type, health checks), path-based rules (`/` -> frontend, `/api/*` -> backend).
- Outputs: `alb_dns_name`, `alb_arn_suffix`, `frontend_tg_arn`, `backend_tg_arn`, `backend_tg_arn_suffix`.

### 6. `ecs`
- Cluster, ECR repos, task definitions, Fargate services.
- CloudWatch log groups `/ecs/<env>/frontend` and `/ecs/<env>/backend`, with `retention_in_days` as a variable. Log groups live here because task definitions reference them.
- Execution role: pull from ECR, `logs:CreateLogStream` and `logs:PutLogEvents` on the log groups, read the DB secret.
- Task role: S3 access only, no CloudWatch permissions.
- Task definitions use the `awslogs` driver. Use placeholder images and variables for image URIs.
- Outputs: `cluster_name`, `frontend_service_name`, `backend_service_name`, `log_group_names`, `backend_task_role_arn`.

### 7. `monitoring` (wired last)
Takes outputs from `alb`, `ecs`, and `rds`.
- SNS topic with an email subscription.
- Alarms, all notifying the SNS topic:

| Resource | Metric | Threshold |
|---|---|---|
| ALB | `HTTPCode_Target_5XX_Count` | > 5 in 5 min |
| ALB target group | `UnHealthyHostCount` | >= 1 for 2 periods |
| ECS service | `CPUUtilization` / `MemoryUtilization` | > 80% for 5 min |
| RDS | `CPUUtilization` | > 80% for 10 min |
| RDS | `FreeStorageSpace` | < 2 GB |
| RDS | `DatabaseConnections` | > 80% of max |

- Metric filter counting `ERROR` lines in the backend log group, with an alarm on spikes.
- One `aws_cloudwatch_dashboard`: ALB requests and 5xx, ECS CPU/memory per service, RDS CPU/connections/storage.
- Thresholds exposed as variables.
- Outputs: `sns_topic_arn`, `dashboard_name`.

## Environments

- `envs/dev` and `envs/prod` call the same modules with separate `.tfvars` files (CIDRs, instance sizes, NAT count, tags, alarm thresholds).
- Log retention: 7 days in dev, 30 in prod.
- Dev uses one NAT Gateway; prod uses one per AZ.
- `backend.tf`: S3 remote state with native locking (`use_lockfile = true`). Leave the bucket name as a placeholder and add a commented bootstrap note on creating a versioned state bucket first.

## CI/CD: `.github/workflows/terraform.yml`

- On pull request: `terraform fmt -check`, `validate`, `plan` (post the plan to the PR).
- On merge to `main`: apply dev automatically; prod requires manual approval through a protected GitHub environment.
- Authenticate with OIDC (`aws-actions/configure-aws-credentials` with `role-to-assume`). No stored access keys.

## README.md

Include:
- Architecture diagram (Mermaid)
- Module table (contents and key outputs)
- How to bootstrap the state bucket (versioned, with locking)
- How to build and push images to ECR
- Per-session workflow: `fmt`, `validate`, `plan`, `apply`, verify in console, `destroy`
- Cost control: NAT Gateway and RDS are the main costs; set an AWS Budget alert before starting; destroy after each session; smallest sizes in dev; keep log retention short
- Definition of done checklist:
  - [ ] App reachable only through the ALB
  - [ ] DB and tasks have no public access
  - [ ] `terraform apply` from an empty account works first try for dev
  - [ ] State is remote and locked
  - [ ] A PR shows a plan, and merge applies it
  - [ ] Logs from both services visible in CloudWatch, and a test alarm sends an email

## Order of work

Build in this order. After each step, run `fmt` and `validate`, then stop and post a short summary of what you built and any open issues. Wait for the owner to say "continue" before the next step.

1. `vpc`
2. `security`
3. `rds`
4. `s3`
5. `alb`
6. `ecs`
7. `monitoring`
8. `envs/dev` wiring
9. `envs/prod`
10. CI workflow
11. README

## Out of scope (the owner will do these by hand)

- EKS module and stretch phase
- `terraform import` and drift exercises
- Pushing images to ECR, confirming the SNS email, creating the state bucket, and creating the GitHub OIDC role

## Final report

When all steps are done, list:
1. Assumptions you made
2. Anything you could not validate
3. Manual steps the owner must do themselves