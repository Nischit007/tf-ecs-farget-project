# Himali Tech: Terraform 3-Tier Application on AWS

This repository defines a three-tier application on AWS with reusable Terraform modules. The web application is reachable through an Application Load Balancer (ALB); frontend and backend tasks and the PostgreSQL database run in private subnets.

## Architecture

```mermaid
flowchart TD
    Internet --> ALB[Application Load Balancer\npublic subnets]
    ALB -->|/| Frontend[ECS Fargate frontend\nprivate subnets]
    ALB -->|/api/*| Backend[ECS Fargate backend\nprivate subnets]
    Backend -->|PostgreSQL| RDS[(RDS PostgreSQL\nprivate subnets)]
    Backend -->|Gateway endpoint| S3[(Application S3 bucket)]
    Private[Private subnet egress] --> NAT[NAT Gateway in public subnet]
    NAT --> Internet
    ALB -. metrics .-> CW[CloudWatch alarms and dashboard]
    Frontend -. logs .-> CW
    Backend -. logs .-> CW
    RDS -. metrics .-> CW
    CW --> SNS[SNS email notifications]
```

Public subnets host the ALB and NAT gateway(s). Private subnets host ECS tasks and RDS. The S3 gateway endpoint sends S3 traffic through AWS's private network. Security groups limit task ingress to the ALB and database ingress to the backend tasks.

## Modules

| Module | Contents | Key outputs |
|---|---|---|
| `vpc` | VPC, AZ-based public/private subnets, internet gateway, configurable NAT gateways, route tables, S3 gateway endpoint | `vpc_id`, `public_subnet_ids`, `private_subnet_ids` |
| `security` | ALB, frontend, backend, and RDS security groups | `alb_sg_id`, `frontend_sg_id`, `backend_sg_id`, `rds_sg_id` |
| `rds` | Private DB subnet group and encrypted PostgreSQL instance with Secrets Manager managed credentials | `db_endpoint`, `db_secret_arn`, `db_instance_identifier` |
| `s3` | Application bucket with public access blocked, encryption, and backend task role access | `bucket_arn`, `bucket_name` |
| `alb` | Internet-facing ALB, frontend/backend IP target groups, HTTP listener and `/api/*` path rule | `alb_dns_name`, `alb_arn_suffix`, target group ARNs and suffixes |
| `ecs` | ECS cluster, ECR repositories, IAM roles, CloudWatch log groups, task definitions, and Fargate services | `cluster_name`, service names, log group names, backend task role ARN, repository URLs |
| `monitoring` | SNS email topic, ALB/ECS/RDS alarms, backend ERROR log metric filter/alarm, CloudWatch dashboard | `sns_topic_arn`, `dashboard_name` |

The environments under `terraform/envs/dev` and `terraform/envs/prod` call these same modules with separate values.

## Before initializing Terraform

Terraform is pinned to `>= 1.6.0` and AWS provider `~> 5.0`. The S3 backend configuration contains a placeholder bucket name. Create a dedicated state bucket before initializing either environment:

1. Create a private S3 bucket in the chosen state region. The bucket name must be globally unique.
2. Enable S3 bucket versioning so earlier state versions can be recovered.
3. Enable default encryption and block all public access.
4. Grant the deployment role access to read/write the state object and use the S3 lock file. Keep state access limited because Terraform state can contain sensitive infrastructure details.
5. Replace `REPLACE_WITH_VERSIONED_TERRAFORM_STATE_BUCKET` in each `backend.tf`, or set the CI repository variable `TF_STATE_BUCKET` (the workflow passes it as a backend override). Set `TF_STATE_REGION` to the state bucket's region if it is not `ap-south-1`.

The backend uses S3 native lock files with `use_lockfile = true`; a DynamoDB lock table is not required. Do not run `terraform init` against a placeholder bucket. Keep dev and prod state keys separate as configured in their `backend.tf` files.

The `.gitignore` excludes `.terraform/`, state files, and ordinary `*.tfvars` files. The example `dev.tfvars` and `prod.tfvars` are explicitly kept tracked and contain no secrets. Do not put passwords, access keys, or other secret values in tfvars.

## Configure AWS access

For local work, authenticate with an AWS role using your approved AWS login method. Do not store long-lived access keys in this repository. The Terraform modules use the active AWS identity and the selected region.

For GitHub Actions, configure GitHub OIDC federation in AWS and create a role with only the permissions needed for the workflow. Set these repository variables:

- `AWS_ROLE_ARN`: role assumed through GitHub OIDC.
- `TF_STATE_BUCKET`: versioned Terraform state bucket name.
- `TF_STATE_REGION`: state bucket region; optional when it is `ap-south-1`.

The role trust policy should limit which GitHub repository and refs/environments can assume it. Configure the GitHub `production` environment with required reviewers before relying on the prod apply gate. The workflow skips authenticated PR plans from forked repositories; formatting and validation still run for those PRs.

## Build and push application images

Replace the placeholder image URIs in `dev.tfvars` or `prod.tfvars` with tagged image URIs from the ECR repositories created by the ECS module. Build and push from the frontend and backend application source directories after the environment has been initialized and the repositories exist.

Example for the frontend (replace placeholders and use the matching application build context):

```sh
AWS_REGION=ap-south-1
AWS_ACCOUNT_ID=123456789012
FRONTEND_REPOSITORY="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/himali-dev/frontend"
IMAGE_TAG=1.0.0

aws ecr get-login-password --region "$AWS_REGION" \
  | docker login --username AWS --password-stdin "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
docker build -t "${FRONTEND_REPOSITORY}:${IMAGE_TAG}" ./frontend
docker push "${FRONTEND_REPOSITORY}:${IMAGE_TAG}"
```

Repeat for the backend repository, for example `himali-dev/backend`, using its application source directory. Set `frontend_image_uri` and `backend_image_uri` to the resulting full image URIs in the appropriate tfvars file. Use immutable version tags rather than `latest`.

## Per-session Terraform workflow

Run the commands from the repository root. Substitute the target environment (`dev` or `prod`) consistently.

```sh
terraform fmt -recursive
terraform -chdir=terraform/envs/dev init -backend-config="bucket=YOUR_STATE_BUCKET"
terraform -chdir=terraform/envs/dev validate
terraform -chdir=terraform/envs/dev plan -var-file=dev.tfvars
```

Review the complete plan before applying. When you choose to deploy, apply the reviewed environment plan, then check the ALB URL, ECS service health, RDS connectivity, CloudWatch logs, and alarm delivery in the AWS console. When the environment is no longer needed, destroy that environment to limit costs.

```sh
terraform -chdir=terraform/envs/dev apply -var-file=dev.tfvars
terraform -chdir=terraform/envs/dev destroy -var-file=dev.tfvars
```

Use `prod` and `prod.tfvars` for production. The GitHub workflow applies dev after a merge to `main`; prod waits for approval configured on the protected `production` environment. The workflow uses OIDC and does not use stored AWS access keys.

## Cost control

- NAT gateways and RDS are the main ongoing costs. Dev uses one NAT gateway; prod uses one NAT gateway per configured AZ.
- Set an AWS Budget alert before starting an environment.
- Keep dev at the smallest suitable database and task sizes, and keep its log retention at seven days.
- Prod log retention is 30 days; adjust it to match your retention needs.
- Destroy temporary environments after each session and review the plan before any apply.
- The RDS connection alarm assumes `max_database_connections = 100` unless configured otherwise. Set this to the connection limit appropriate for the chosen PostgreSQL instance class.

## Definition of done

- [ ] The application is reachable only through the ALB.
- [ ] The database and tasks have no public access.
- [ ] `terraform apply` from an empty account works first try for dev.
- [ ] State is remote and locked.
- [ ] A PR shows a plan, and merge applies it.
- [ ] Logs from both services are visible in CloudWatch, and a test alarm sends an email.

## Current validation note

Formatting completed during implementation. Terraform validation could not complete in the development environment because it could not reach `registry.terraform.io` to download the AWS provider. Run init and validate once provider registry access is available. No AWS resources were created as part of this repository work.
