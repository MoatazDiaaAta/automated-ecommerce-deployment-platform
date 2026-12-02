# ---------- Account ID (عشان اسم الـ bucket يبقى فريد) ----------
data "aws_caller_identity" "current" {}

# ---------- S3 Bucket (backups + Jenkins artifacts) ----------
resource "aws_s3_bucket" "ecommerce_bucket" {
  bucket        = "${var.project_name}-${data.aws_caller_identity.current.account_id}-bucket"
  force_destroy = true

  tags = { Name = "${var.project_name}-bucket" }
}

# ---------- Versioning ----------
resource "aws_s3_bucket_versioning" "ecommerce_bucket_versioning" {
  bucket = aws_s3_bucket.ecommerce_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

# ---------- منع الوصول العام (الوصول بس عن طريق الـ IAM Role) ----------
resource "aws_s3_bucket_public_access_block" "ecommerce_bucket_block" {
  bucket = aws_s3_bucket.ecommerce_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}