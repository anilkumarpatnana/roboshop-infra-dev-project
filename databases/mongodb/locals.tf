locals {

    db_subnet_ids = split(",",data.aws_ssm_parameter.db_subnet_ids.value)




}