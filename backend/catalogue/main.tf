module "catalogue" {

    source = "git::https://github.com/anilkumarpatnana/terraform-ec2-module.git?ref=main"
    project  = var.project
    environment = var.environment
    instance_name = local.component
    instance_type = var.instance_type
    vpc_security_group_ids = [local.catalogue_sg_id]
    subnet_ids = [local.private_subnet_ids[0]]
    ami_id = local.ami_id

    ec2_tags = local.common_tags
  
}

resource "terraform_data" "bootstrap" {


 triggers_replace = [
        module.catalogue.private_ip
 ]
 


 connection {
   type = "ssh"
   user = "ec2-user"
   password = "DevOps321"
   host = module.catalogue.private_ip
 }

 provisioner "file" {

    source = "${path.module}/bootstrap.sh"
    destination = "/tmp/bootstrap.sh"
   
 }

 provisioner "remote-exec" {

    inline = [ 
        "chmod +x /tmp/bootstrap.sh",
        "sudo sh /tmp/bootstrap.sh"
     ]
   
 }


depends_on = [ aws_route53_record.main ]

}


resource "aws_route53_record" "main" {

    name = "${local.component}-${var.environment}.${local.domain_name}"
    type = "A"
    zone_id = local.zone_id
    records = [module.catalogue.private_ip]
    ttl = 1
  
}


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

