locals {


    domain_name = "anilkumarpatnana.online"

    zone_id = data.aws_route53_zone.zone_id.zone_id

    common_name = "${var.project}-${var.environment}-${local.component}"

    common_tags = {

    project = var.project

    environment  = var.environment

    terraform = "true"
    

    }

    component = "cdn"



}