# ---------- IAM Role للـ EC2s ----------
resource "aws_iam_role" "ecommerce_ec2_role" {
  name = "${var.project_name}-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })

  tags = { Name = "${var.project_name}-ec2-role" }
}

# ---------- صلاحية على الـ bucket ده بس ----------
resource "aws_iam_role_policy" "ecommerce_s3_access" {
  name = "${var.project_name}-s3-access"
  role = aws_iam_role.ecommerce_ec2_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ListBucket"
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = aws_s3_bucket.ecommerce_bucket.arn
      },
      {
        Sid      = "ReadWriteObjects"
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
        Resource = "${aws_s3_bucket.ecommerce_bucket.arn}/*"
      }
    ]
  })
}

# ---------- Instance Profile (بيربط الـ Role بالـ EC2) ----------
resource "aws_iam_instance_profile" "ecommerce_ec2_profile" {
  name = "${var.project_name}-ec2-profile"
  role = aws_iam_role.ecommerce_ec2_role.name
}