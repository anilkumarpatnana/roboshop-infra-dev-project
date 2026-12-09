locals {

    domain_name = "anilkumarpatnana.online"

    zone_id = data.aws_ssm_parameter.zone_id.value

    common_name = "${var.project}-${var.environment}-${local.component}"

    common_tags = {

    project = var.project

    environment  = var.environment

    terraform = "true"
    

    }

    component = "cart"



}