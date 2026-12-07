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
  desired_capacity          = 4
  force_delete              = true
  vpc_zone_identifier       = [local.private_subnet_ids[0]]
  
  launch_template {
    name = aws_launch_template.catalogue.name
    version = "$Latest"
  }

  target_group_arns = [aws_lb_target_group.catalogue.arn]
tag {
    key                 = "Name"
    value               = "${var.project}-${var.environment}-${local.component}"
    propagate_at_launch = true
  }
}

