# ---------- Application Load Balancer ----------
resource "aws_lb" "ecommerce_alb" {
  name               = "${var.project_name}-alb"
  load_balancer_type = "application"
  internal           = false
  security_groups    = [aws_security_group.ecommerce_alb_sg.id]
  subnets = [
    aws_subnet.ecommerce_public_subnet_1.id,
    aws_subnet.ecommerce_public_subnet_2.id
  ]

  tags = { Name = "${var.project_name}-alb" }
}

# ---------- Target Group (الـ worker على NodePort الـ Ingress) ----------
resource "aws_lb_target_group" "ecommerce_tg" {
  name     = "${var.project_name}-tg"
  port     = var.ingress_nodeport
  protocol = "HTTP"
  vpc_id   = aws_vpc.ecommerce_vpc.id

  health_check {
    path                = "/"
    port                = "traffic-port"
    protocol            = "HTTP"
    matcher             = "200-404"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = { Name = "${var.project_name}-tg" }
}

# ---------- ربط الـ worker بالـ Target Group ----------
resource "aws_lb_target_group_attachment" "ecommerce_tg_worker" {
  target_group_arn = aws_lb_target_group.ecommerce_tg.arn
  target_id        = aws_instance.ecommerce_worker.id
  port             = var.ingress_nodeport
}

# ---------- Listener على بورت 80 ----------
resource "aws_lb_listener" "ecommerce_http" {
  load_balancer_arn = aws_lb.ecommerce_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.ecommerce_tg.arn
  }
}