# ---------- ALB Security Group ----------
resource "aws_security_group" "ecommerce_alb_sg" {
  name        = "${var.project_name}-alb-sg"
  description = "Public HTTP to the load balancer"
  vpc_id      = aws_vpc.ecommerce_vpc.id

  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "NodePorts inside VPC only"
    from_port   = 30000
    to_port     = 32767
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  tags = { Name = "${var.project_name}-alb-sg" }
}

# ---------- Master Security Group ----------
resource "aws_security_group" "ecommerce_master_sg" {
  name        = "${var.project_name}-master-sg"
  description = "Kubernetes control plane and Jenkins"
  vpc_id      = aws_vpc.ecommerce_vpc.id

  ingress {
    description = "SSH from allowed IPs"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
  }

  ingress {
    description = "Jenkins UI from allowed IPs"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
  }

  ingress {
    description = "Kubernetes API from VPC (worker join) and allowed IPs (kubectl)"
    from_port   = 6443
    to_port     = 6443
    protocol    = "tcp"
    cidr_blocks = concat([var.vpc_cidr], var.allowed_cidr_blocks)
  }

  egress {
    description = "Outbound (apt, docker pull, git)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-master-sg" }
}

# ---------- Worker Security Group ----------
resource "aws_security_group" "ecommerce_worker_sg" {
  name        = "${var.project_name}-worker-sg"
  description = "Kubernetes worker (services, Prometheus, Grafana)"
  vpc_id      = aws_vpc.ecommerce_vpc.id

  ingress {
    description = "SSH from allowed IPs"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
  }

  ingress {
    description     = "NodePorts from ALB only (website)"
    from_port       = 30000
    to_port         = 32767
    protocol        = "tcp"
    security_groups = [aws_security_group.ecommerce_alb_sg.id]
  }

  ingress {
    description = "Grafana NodePort from allowed IPs"
    from_port   = var.grafana_nodeport
    to_port     = var.grafana_nodeport
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
  }

  ingress {
    description = "Prometheus NodePort from allowed IPs"
    from_port   = var.prometheus_nodeport
    to_port     = var.prometheus_nodeport
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
  }

  egress {
    description = "Outbound (apt, docker pull)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-worker-sg" }
}

# ---------- Master <-> Worker ----------
resource "aws_security_group_rule" "ecommerce_master_from_worker" {
  type                     = "ingress"
  description              = "Cluster traffic from worker"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.ecommerce_master_sg.id
  source_security_group_id = aws_security_group.ecommerce_worker_sg.id
}

resource "aws_security_group_rule" "ecommerce_worker_from_master" {
  type                     = "ingress"
  description              = "Cluster traffic from master"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.ecommerce_worker_sg.id
  source_security_group_id = aws_security_group.ecommerce_master_sg.id
}

# ---------- RDS Security Group ----------
resource "aws_security_group" "ecommerce_rds_sg" {
  name        = "${var.project_name}-rds-sg"
  description = "PostgreSQL access from Kubernetes nodes only"
  vpc_id      = aws_vpc.ecommerce_vpc.id

  ingress {
    description = "PostgreSQL from master and worker nodes"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    security_groups = [
      aws_security_group.ecommerce_master_sg.id,
      aws_security_group.ecommerce_worker_sg.id
    ]
  }

  tags = { Name = "${var.project_name}-rds-sg" }
}