resource "aws_ec2_instance_state" "catalogue" {
 
    instance_id = module.catalogue.instance_id
    state = "stopped"

    depends_on = [ terraform_data.bootstrap ]

}

resource "aws_ami_from_instance" "catalogue" {

    name = "${var.project}-${var.environment}-${local.component}-ami"
    source_instance_id = module.catalogue.instance_id

    depends_on = [ aws_ec2_instance_state.catalogue ]

tags = merge(local.common_tags,
    {
      Name = "${var.project}-${var.environment}-${local.component}-ami"
    }
    )

  
}

resource "aws_launch_template" "catalogue" {
  name = "${var.project}-${var.environment}-${local.component}-launch_template"

  image_id = aws_ami_from_instance.catalogue.id

  instance_type = "t3.micro"

  vpc_security_group_ids = [local.catalogue_sg_id]

  update_default_version = true


  tag_specifications {
    resource_type = "instance"

    tags = merge(local.common_tags,
    {
      Name = "${var.project}-${var.environment}-${local.component}-launch_template"
    }
    )
  }

}

resource "aws_lb_target_group" "catalogue" {
  name = "${var.project}-${var.environment}-${local.component}-TG"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = local.vpc_id
  deregistration_delay = 10


  health_check {
    path                = "/health"
    port                = "traffic-port"
    protocol            = "HTTP"
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 10
    matcher             = "200-299"
  }
}


resource "aws_autoscaling_group" "catalogue" {
  name = "${var.project}-${var.environment}-${local.component}-ASG"
  max_size                  = 5
  min_size                  = 2
  health_check_grace_period = 300
  health_check_type         = "ELB"
  desired_capacity          = 2
  force_delete              = true
  vpc_zone_identifier       = [local.private_subnet_ids[0]]
  
  launch_template {
    name = aws_launch_template.catalogue.name
    version = "$Latest"
  }

  target_group_arns = [aws_lb_target_group.catalogue.arn]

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

resource "aws_autoscaling_policy" "catalogue" {
  name = "${var.project}-${var.environment}-${local.component}-ASPolicy"
  autoscaling_group_name = aws_autoscaling_group.catalogue.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = 75.0
  }

    

}

resource "aws_lb_listener_rule" "catalogue" {
  listener_arn = local.backend_alb_listener_arn
  priority     = 20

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

resource "terraform_data" "terminate_catalogue_instance" {

  triggers_replace = [
    module.catalogue.instance_id
  ]

  depends_on = [ aws_autoscaling_policy.catalogue ]

  provisioner "local-exec" {

    command = "aws ec2 terminate-instances --instance-ids ${module.catalogue.instance_id}"

  }
  
}




