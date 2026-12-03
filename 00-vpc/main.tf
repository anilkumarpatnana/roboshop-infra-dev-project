module "vpc" {

    source = "git::https://github.com/anilkumarpatnana/terraform-vpc-module.git?ref=main"

    project = var.project
    environment = var.environment
    vpc_cidr = var.vpc_cidr

    cidr_block_public_subnet =  ["10.0.1.0/24","10.0.2.0/24"]
    cidr_block_private_subnet = ["10.0.11.0/24","10.0.12.0/24"]
    cidr_block_db_subnet    =   ["10.0.21.0/24","10.0.22.0/24"]
    
    is_peering_required = false

}

resource "aws_ssm_parameter" "ami_id" {

    type = "String"
    name = "/${var.project}/${var.environment}/ami_id"
    value = "ami-0055977a6e828a4f4"
  
}