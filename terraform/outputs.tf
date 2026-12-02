# ---------- IPs للـ Ansible ----------
output "master_public_ip" {
  description = "SSH / Ansible / Jenkins"
  value       = aws_instance.ecommerce_master.public_ip
}

output "worker_public_ip" {
  description = "SSH / Ansible"
  value       = aws_instance.ecommerce_worker.public_ip
}

output "master_private_ip" {
  description = "kubeadm init/join (بيفضل ثابت)"
  value       = aws_instance.ecommerce_master.private_ip
}

output "worker_private_ip" {
  value = aws_instance.ecommerce_worker.private_ip
}

# ---------- روابط الخدمات ----------
output "jenkins_url" {
  value = "http://${aws_instance.ecommerce_master.public_ip}:8080"
}

output "grafana_url" {
  value = "http://${aws_instance.ecommerce_worker.public_ip}:${var.grafana_nodeport}"
}

output "prometheus_url" {
  value = "http://${aws_instance.ecommerce_worker.public_ip}:${var.prometheus_nodeport}"
}

output "website_url" {
  description = "رابط الموقع عن طريق الـ ALB"
  value       = "http://${aws_lb.ecommerce_alb.dns_name}"
}

# ---------- الداتابيز والـ S3 ----------
output "rds_endpoint" {
  description = "DB_HOST للـ pods"
  value       = aws_db_instance.ecommerce_postgres.address
}

output "s3_bucket_name" {
  value = aws_s3_bucket.ecommerce_bucket.bucket
}