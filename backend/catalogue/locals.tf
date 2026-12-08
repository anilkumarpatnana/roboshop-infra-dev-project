locals {

    private_subnet_ids = split(",",data.aws_ssm_parameter.private_subnet_ids.value)

    ami_id = data.aws_ssm_parameter.ami_id.value

    catalogue_sg_id = data.aws_ssm_parameter.catalogue_sg_id.value


    vpc_id = data.aws_ssm_parameter.vpc_id.value

    backend_alb_listener_arn = data.aws_ssm_parameter.backend_alb_listener_arn.value



    domain_name = "anilkumarpatnana.online"

    zone_id = data.aws_route53_zone.zone_id.zone_id

    common_name = "${var.project}-${var.environment}-${local.component}"

    common_tags = {

    project = var.project

    environment  = var.environment

    terraform = "true"
    

    }

    component = "catalogue"



}