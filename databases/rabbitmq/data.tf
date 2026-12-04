data "aws_ssm_parameter" "db_subnet_ids" {

    name ="/${var.project}/${var.environment}/db_subnet_ids"
  
}

data "aws_ssm_parameter" "ami_id" {

    name ="/${var.project}/${var.environment}/ami_id"
  
}

data "aws_ssm_parameter" "rabbitmq_sg_id" {

    name ="/${var.project}/${var.environment}/rabbitmq_sg_id"
  
}

data "aws_route53_zone" "zone_id" {

    name = "anilkumarpatnana.online"
    private_zone = false
}


  
