locals {

    public_subnet_ids = split(",",data.aws_ssm_parameter.public_subnet_ids.value)[0]

    ami_id = data.aws_ssm_parameter.ami_id.value

    bastion_sg_id = data.aws_ssm_parameter.bastion_sg_id.value

    common_name = "${var.project}-${var.environment}"
    Name = "${local.common_name}-bastion"

    common_tags = {

    project = var.project

    environment  = var.environment

    terraform = "true"
    
    Name  = local.common_name

    }

    component = "bastion"



}