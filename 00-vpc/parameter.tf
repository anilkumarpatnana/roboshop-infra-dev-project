resource "aws_ssm_parameter" "vpc_id" {

    name = "/${var.project}/${var.environment}/vpc_id"
    type = "String"
    value = module.vpc.vpc_id
  
}

resource "aws_ssm_parameter" "public_subnet_ids" {

    name = "/${var.project}/${var.environment}/public_subnet_ids"
    type = "StringList"
    value = join(",", module.vpc.public_subnet_ids)
}


resource "aws_ssm_parameter" "private_subnet_ids" {

    name = "/${var.project}/${var.environment}/private_subnet_ids"
    type = "StringList"
    value = join(",", module.vpc.private_subnet_ids)
  
}


resource "aws_ssm_parameter" "db_subnet_ids" {

    name = "/${var.project}/${var.environment}/db_subnet_ids"
    type = "StringList"
    value = join(",", module.vpc.db_subnet_ids)
  
}

resource "aws_ssm_parameter" "public_route_table_id" {

    name = "/${var.project}/${var.environment}/public_route_table_id"
    type = "String"
    value = module.vpc.public_route_table_id
  
}

resource "aws_ssm_parameter" "private_route_table_id" {

    name = "/${var.project}/${var.environment}/private_route_table_id"
    type = "String"
    value = module.vpc.private_route_table_id
  
}

resource "aws_ssm_parameter" "db_route_table_id" {

    name = "/${var.project}/${var.environment}/db_route_table_id"
    type = "String"
    value = module.vpc.db_route_table_id
  
}

resource "aws_ssm_parameter" "igw_id" {

    name = "/${var.project}/${var.environment}/igw_id"
    type = "String"
    value = module.vpc.igw_id
}

resource "aws_ssm_parameter" "natgw_id" {

    name = "/${var.project}/${var.environment}/natgw_id"
    type = "String"
    value = module.vpc.natgw_id
}


resource "aws_ssm_parameter" "eip_id" {

    name = "/${var.project}/${var.environment}/eip_id"
    type = "String"
    value = module.vpc.eip_id
}

resource "aws_ssm_parameter" "eip_address" {

    name = "/${var.project}/${var.environment}/eip_address"
    type = "String"
    value = module.vpc.eip_address
}

resource "aws_ssm_parameter" "zone_id" {

  name = "/${var.project}/${var.environment}/zone_id"
  type = "String"
  value = data.aws_route53_zone.zone_id.id
  
}








