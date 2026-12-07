# Automated E-Commerce Deployment Platform

A multi-service e-commerce platform deployed on AWS with infrastructure as code,
containerization, CI/CD, Kubernetes and monitoring.

## Architecture

![Architecture](Documentation/architecture.png)

**Request flow:** Users → Internet Gateway → ALB → Traefik (Worker) → services → RDS PostgreSQL.
**CI/CD flow:** GitHub → Jenkins (team member's machine) → Docker Hub → `kubectl apply` on the cluster.

---

## Infrastructure (Terraform)

The AWS infrastructure is provisioned with Terraform, split into modules.

### What it creates (us-east-1)

- **VPC**: 2 public + 2 private subnets across 2 AZs, Internet Gateway
- **EC2**: Master (t3.medium, Kubernetes control plane) and Worker (t3.large, app services, Prometheus, Grafana), Ubuntu 22.04
- **RDS**: PostgreSQL 16 in private subnets, reachable from the EC2 nodes only
- **ALB**: HTTP 80, forwards to the Worker on Traefik NodePort 30080
- **S3**: versioned private bucket, accessed by the EC2 nodes through an IAM Role (no access keys)
- **Security Groups**: least privilege (SSH, kubectl, Grafana and Prometheus only from `allowed_cidr_blocks`)

### Structure

```
terraform/
├── main.tf, variables.tf, outputs.tf, provider.tf
├── terraform.tfvars.example
└── modules/  vpc | security | ec2 | rds | s3 | iam | alb
```

### Usage

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # set key_name, db_password, allowed_cidr_blocks
terraform init
terraform plan
terraform apply
terraform output      # IPs, RDS endpoint, ALB URL, S3 bucket name
terraform destroy     # when finished, to avoid AWS costs
```

### Fixed ports

| Service | NodePort |
|---|---|
| Traefik (ALB target) | 30080 |
| Grafana | 32000 |
| Prometheus | 32090 |

### Notes

- Pre-requisite: an EC2 key pair named `ecommerce-key` must exist in us-east-1.
- Public IPs change on every `apply`; use `terraform output` for the current values.
- Only one person runs `apply`/`destroy` (the state file is local).
- `terraform.tfvars`, `*.tfstate` and `*.pem` are git-ignored and must never be committed.

---

## Docker & Docker Compose

_TODO: team member to add this section._

## Kubernetes

_TODO: team member to add this section._

## Ansible

_TODO: team member to add this section._

## CI/CD (Jenkins)

_TODO: team member to add this section._

## Monitoring (Prometheus & Grafana)

_TODO: team member to add this section._