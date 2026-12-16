resource "aws_lb" "backend_alb" {
  name = "${var.project}-${var.environment}-${local.component}"
  internal           = true
  load_balancer_type = "application"
  security_groups    = [local.backend_alb_sg_id]
  subnets            = local.private_subnet_ids

  enable_deletion_protection = false  # should be true in real projects.

  tags = merge(local.common_tags, {
    Name = "${var.project}-${var.environment}-${local.component}"
  })
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.backend_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "fixed-response"
    
    fixed_response {
      content_type = "text/html"
      message_body = "<h1>Hi I am from Backend alb</h1>"
      status_code = "200"
    }
  }
}



resource "aws_ssm_parameter" "backend-alb-listener-arn" {

  name = "/${var.project}/${var.environment}/backend_alb_listener_arn"
  type = "String"
  value = aws_lb_listener.http.arn
  
}
resource "aws_route53_record" "backend-alb" {
  zone_id = local.zone_id
  name    = "*.${local.component}-${var.environment}.${local.domain_name}"
  type    = "A"

  alias {
    name                   = aws_lb.backend_alb.dns_name
    zone_id                = aws_lb.backend_alb.zone_id
    evaluate_target_health = true
  }
  allow_overwrite = true
}
resource "aws_lb_listener_rule" "catalogue" {
  listener_arn = local.backend_alb_listener_arn
  priority     = 10

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.catalogue.arn
  }

  condition {
    host_header {
      values = ["${local.component}.backend-alb-${var.environment}.${local.domain_name}"]
    }
  }
}

resource "aws_lb_listener_rule" "user" {
  listener_arn = local.backend_alb_listener_arn
  priority     = 20

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.user.arn
  }

  condition {
    host_header {
      values = ["${local.component}.backend-alb-${var.environment}.${local.domain_name}"]
    }
  }
}

resource "aws_lb_listener_rule" "cart" {
  listener_arn = local.backend_alb_listener_arn
  priority     = 30

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.cart.arn
  }

  condition {
    host_header {
      values = ["${local.component}.backend-alb-${var.environment}.${local.domain_name}"]
    }
  }
}
resource "aws_lb_listener_rule" "shipping" {
  listener_arn = local.backend_alb_listener_arn
  priority     = 40

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.shipping.arn
  }

  condition {
    host_header {
      values = ["${local.component}.backend-alb-${var.environment}.${local.domain_name}"]
    }
  }
}

resource "aws_lb_listener_rule" "payment" {
  listener_arn = local.backend_alb_listener_arn
  priority     = 50

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.payment.arn
  }

  condition {
    host_header {
      values = ["${local.component}.backend-alb-${var.environment}.${local.domain_name}"]
    }
  }
}