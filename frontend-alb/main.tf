resource "aws_lb" "frontend_alb" {
  name = "${var.project}-${var.environment}-${local.component}"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [local.frontend_alb_sg_id]
  subnets            = local.public_subnet_ids

  enable_deletion_protection = false  # should be true in real projects.

  tags = merge(local.common_tags, {
    Name = "${var.project}-${var.environment}-${local.component}"
  })
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.frontend_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "fixed-response"
    
    fixed_response {
      content_type = "text/html"
      message_body = "<h1>Hi I am from Frontend alb</h1>"
      status_code = "200"
    }
  }
}

resource "aws_ssm_parameter" "zone_id" {

  name = "/${var.project}/${var.environment}/zone_id"
  type = "String"
  value = data.aws_route53_zone.zone_id.id
  
}

resource "aws_ssm_parameter" "frontend_alb_listener_arn" {

  name = "/${var.project}/${var.environment}/frontend_alb_listener_arn"
  type = "String"
  value = aws_lb_listener.http.arn
  
}
resource "aws_route53_record" "frontend_alb" {
  zone_id = local.zone_id
  name    = "*.${local.component}-${var.environment}.${local.domain_name}"
  type    = "A"

  alias {
    name                   = aws_lb.frontend_alb.dns_name
    zone_id                = aws_lb.frontend_alb.zone_id
    evaluate_target_health = true
  }
  allow_overwrite = true
}