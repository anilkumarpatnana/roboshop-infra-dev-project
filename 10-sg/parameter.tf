resource "aws_ssm_parameter" "name" {
     count = length(var.sg_names)
     type = "String"
     name = "/${var.project}/${var.environment}/${var.sg_names[count.index]}_sg_id"  # /roboshop/dev/mongodb_sg_id
     value = module.sg[count.index].sg_id
     overwrite = true
}