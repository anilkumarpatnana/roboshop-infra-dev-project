module "vpc" {

    source = "../../terraform-vpc-module/terraform-vpc-module"

    project = var.project
    environment = var.environment
    vpc_cidr = var.vpc_cidr

    cidr_block_public_subnet =  ["10.0.1.0/24","10.0.2.0/24"]
    cidr_block_private_subnet = ["10.0.11.0/24","10.0.12.0/24"]
    cidr_block_db_subnet    =   ["10.0.21.0/24","10.0.22.0/24"]
    
    is_peering_required = false

}