locals {

    db_subnet_ids = split(",",data.aws_ssm_parameter.db_subnet_ids.value)[0]

    ami_id = data.aws_ssm_parameter.ami_id.value

    rabbitmq_sg_id = data.aws_ssm_parameter.rabbitmq_sg_id.value

    domain_name = "anilkumarpatnana.online"

    zone_id = data.aws_route53_zone.zone_id.zone_id

    common_name = "${var.project}-${var.environment}-${local.component}"

    common_tags = {

    project = var.project

    environment  = var.environment

    terraform = "true"
    

    }

    component = "rabbitmq"



}