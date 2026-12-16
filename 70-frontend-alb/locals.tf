locals {

    public_subnet_ids = split(",",data.aws_ssm_parameter.public_subnet_ids.value)


    frontend_alb_sg_id = data.aws_ssm_parameter.frontend_alb_sg_id.value

frontend_alb_certificate_arn = data.aws_ssm_parameter.frontend_alb_certificate_arn.value


    domain_name = "anilkumarpatnana.online"

    zone_id = data.aws_route53_zone.zone_id.id

    common_name = "${var.project}-${var.environment}-${local.component}"

    common_tags = {

    project = var.project

    environment  = var.environment

    terraform = "true"
    

    }

    component = "frontend-alb"



}