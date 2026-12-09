data "aws_ssm_parameter" "zone_id" {

    name = "/${var.project}/${var.environment}/zone_id"
  
}