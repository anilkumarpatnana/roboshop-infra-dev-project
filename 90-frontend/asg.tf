resource "aws_ec2_instance_state" "frontend" {
  instance_id = module.frontend.instance_id
  state       = "stopped"

  depends_on = [terraform_data.bootstrap]
}

resource "aws_ami_from_instance" "frontend" {
  name               = "${var.project}-${var.environment}-${local.component}-ami"
  source_instance_id = module.frontend.instance_id

  depends_on = [aws_ec2_instance_state.frontend]

  tags = merge(local.common_tags, {
    Name = "${var.project}-${var.environment}-${local.component}-ami"
  })
}

resource "aws_launch_template" "frontend" {
  name                   = "${var.project}-${var.environment}-${local.component}-launch_template"
  image_id               = aws_ami_from_instance.frontend.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [local.frontend_sg_id]
  update_default_version = true

  tag_specifications {
    resource_type = "instance"

    tags = merge(local.common_tags, {
      Name = "${var.project}-${var.environment}-${local.component}-launch_template"
    })
  }
}

resource "aws_lb_target_group" "frontend" {
  name_prefix          = "fe-tg-"
  port                 = 80
  protocol             = "HTTP"
  vpc_id               = local.vpc_id
  deregistration_delay = 10

  health_check {
    path                = "/"
    port                = "traffic-port"
    protocol            = "HTTP"
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 10
    matcher             = "200-299"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_autoscaling_group" "frontend" {
  name                      = "${var.project}-${var.environment}-${local.component}-ASG"
  max_size                  = 5
  min_size                  = 2
  health_check_grace_period = 300
  health_check_type         = "ELB"
  desired_capacity          = 2
  force_delete              = true
  vpc_zone_identifier       = local.public_subnet_ids

  launch_template {
    name    = aws_launch_template.frontend.name
    version = "$Latest"
  }

  target_group_arns = [aws_lb_target_group.frontend.arn]

  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 50
    }
    triggers = ["launch_template"]
  }

  tag {
    key                 = "Name"
    value               = "${var.project}-${var.environment}-${local.component}"
    propagate_at_launch = true
  }

  timeouts {
    delete = "15m"
  }
}

resource "aws_autoscaling_policy" "frontend" {
  name                   = "${var.project}-${var.environment}-${local.component}-ASPolicy"
  autoscaling_group_name = aws_autoscaling_group.frontend.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 75.0
  }
}

resource "aws_lb_listener_rule" "frontend" {
  listener_arn = local.frontend_alb_listener_arn
  priority     = 10

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.frontend.arn
  }

  condition {
    host_header {
      values = ["${var.project}-${var.environment}.${local.domain_name}", "${var.project}-${var.environment}-cdn.${local.domain_name}"]
    }
  }
}

resource "terraform_data" "terminate_frontend_instance" {
  triggers_replace = [
    module.frontend.instance_id
  ]

  depends_on = [aws_autoscaling_policy.frontend]

  provisioner "local-exec" {
    command = "aws ec2 terminate-instances --instance-ids ${module.frontend.instance_id}"
  }
}