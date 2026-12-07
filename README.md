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

Ansible is used to automate the preparation and configuration of the Kubernetes infrastructure across the master and worker EC2 instances.

### Ansible Directory Structure

```text
ansible/
├── ansible.cfg
├── requirements.yml
├── inventory/
│   ├── hosts.ini
│   └── hosts.example.ini
├── group_vars/
│   └── all.yml
├── playbooks/
│   ├── site.yml
│   ├── prerequisites.yml
│   ├── control-plane.yml
│   └── worker.yml
└── roles/
    ├── common/
    ├── containerd/
    ├── kubernetes/
    ├── control_plane/
    ├── flannel/
    └── worker/
```

### Implemented Configuration

- **Common:** Updates package information, installs required system utilities, disables swap, loads kernel modules, configures networking parameters, and sets hostnames.
- **Containerd:** Installs and configures containerd as the Kubernetes container runtime, with SystemdCgroup enabled.
- **Kubernetes:** Configures the official Kubernetes APT repository and installs kubelet, kubeadm, and kubectl on the appropriate nodes.
- **Control Plane:** Initializes the Kubernetes control plane using kubeadm and configures the kubeconfig file.
- **Flannel:** Deploys Flannel as the cluster Pod network plugin using the `10.244.0.0/16` Pod network CIDR.
- **Worker:** Generates a temporary kubeadm join command and joins worker nodes to the cluster when they have not already joined.

### Deployment

1. Configure the Ansible inventory in `inventory/hosts.ini` with the master and worker private IP addresses.
2. Configure the required variables in `group_vars/all.yml`.
3. Ensure SSH connectivity and sudo privileges are available for both nodes.
4. Run the complete deployment from the Ansible directory:

```bash
cd ansible
ansible-playbook playbooks/site.yml
```

The main playbook orchestrates the deployment in the following order:

1. `prerequisites.yml`
2. `control-plane.yml`
3. `worker.yml`

### Verification

Check the Kubernetes nodes:

```bash
kubectl get nodes -o wide
```

Check all cluster pods:

```bash
kubectl get pods -A
```

Check Ansible playbook syntax:

```bash
ansible-playbook playbooks/site.yml --syntax-check
```

The deployment uses conditional tasks to avoid reinitializing an existing control plane or joining an already registered worker node.

**Security:** The actual inventory file containing server connection details is excluded from Git. Use `hosts.example.ini` as a template and never commit private SSH keys or sensitive credentials.

## CI/CD (Jenkins)

_TODO: team member to add this section._

## Monitoring (Prometheus & Grafana)

_TODO: team member to add this section._
