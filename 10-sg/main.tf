module "sg" {
    count = length(var.sg_names)
    source = "git::https://github.com/anilkumarpatnana/terraform-sg-module.git?ref=main"
    project = var.project
    environment = var.environment
    vpc_id = local.vpc_id
    sg_names = replace(var.sg_names[count.index], "_" , "-")

}