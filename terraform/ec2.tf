# ---------- Ubuntu 22.04 AMI ----------
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# ---------- Master (Kubernetes control plane + Jenkins) ----------
resource "aws_instance" "ecommerce_master" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  key_name                    = var.key_name
  subnet_id                   = aws_subnet.ecommerce_public_subnet_1.id
  vpc_security_group_ids      = [aws_security_group.ecommerce_master_sg.id]
  iam_instance_profile        = aws_iam_instance_profile.ecommerce_ec2_profile.name
  associate_public_ip_address = true

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }

  tags = {
    Name = "${var.project_name}-master"
    Role = "master"
  }
}

# ---------- Worker (services + Prometheus + Grafana) ----------
resource "aws_instance" "ecommerce_worker" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.worker_instance_type
  key_name                    = var.key_name
  subnet_id                   = aws_subnet.ecommerce_public_subnet_2.id
  vpc_security_group_ids      = [aws_security_group.ecommerce_worker_sg.id]
  iam_instance_profile        = aws_iam_instance_profile.ecommerce_ec2_profile.name
  associate_public_ip_address = true

  root_block_device {
    volume_size = 40
    volume_type = "gp3"
  }

  tags = {
    Name = "${var.project_name}-worker"
    Role = "worker"
  }
}