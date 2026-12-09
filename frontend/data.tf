data "aws_ssm_parameter" "public_subnet_ids" {

    name ="/${var.project}/${var.environment}/public_subnet_ids"
  
}

data "aws_ssm_parameter" "ami_id" {

    name ="/${var.project}/${var.environment}/ami_id"
  
}

data "aws_ssm_parameter" "frontend_sg_id" {

    name ="/${var.project}/${var.environment}/frontend_sg_id"
  
}

data "aws_route53_zone" "zone_id" {

    name = "anilkumarpatnana.online"
    private_zone = false
}

data "aws_ssm_parameter" "vpc_id" {

    name ="/${var.project}/${var.environment}/vpc_id"
  
}

data "aws_ssm_parameter" "frontend_alb_listener_arn" {

    name ="/${var.project}/${var.environment}/frontend_alb_listener_arn"
  
}

  
