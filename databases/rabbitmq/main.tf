module "rabbitmq" {

    source = "git::https://github.com/anilkumarpatnana/terraform-ec2-module.git?ref=main"
    project  = var.project
    environment = var.environment
    instance_name = local.component
    instance_type = var.instance_type
    vpc_security_group_ids = [local.rabbitmq_sg_id]
    subnet_ids = [local.db_subnet_ids]
    ami_id = local.ami_id

    ec2_tags = local.common_tags

    # iam_instance_profile = aws_iam_instance_profile.rabbitmq_ec2_profile.name
}

# resource "terraform_data" "bootstrap" {


#  triggers_replace = [
#         module.rabbitmq.private_ip
#  ]
 


#  connection {
#    type = "ssh"
#    user = "ec2-user"
#    password = "DevOps321"
#    host = module.rabbitmq.private_ip
#  }

#  provisioner "file" {

#     source = "${path.module}/bootstrap.sh"
#     destination = "/tmp/bootstrap.sh"
   
#  }

#  provisioner "remote-exec" {

#     inline = [ 
#         "chmod +x /tmp/bootstrap.sh",
#         "sudo sh /tmp/bootstrap.sh"
#      ]
   
#  }

#  depends_on = [ aws_route53_record.main ]

# }


resource "aws_route53_record" "main" {

    name = "${local.component}-${var.environment}.${local.domain_name}"
    type = "A"
    zone_id = local.zone_id
    records = [module.rabbitmq.private_ip]
    ttl = 1
}

resource "aws_ssm_parameter" "rabbitmq_user" {

    name = "/${var.project}/${var.environment}/${local.component}/rabbitmq_user"
    type = "String"
    value = "roboshop"
  
}

resource "aws_ssm_parameter" "rabbitmq_password" {

    name = "/${var.project}/${var.environment}/${local.component}/rabbitmq_password"
    type = "String"
    value = "roboshop123"
  
}

resource "aws_ssm_parameter" "rabbitmq_amqp_user" {

    name = "/${var.project}/${var.environment}/${local.component}/rabbitmq_amqp_user"
    type = "String"
    value = "RoboShop@1"
  
}

resource "aws_ssm_parameter" "rabbitmq_amqp_password" {

    name = "/${var.project}/${var.environment}/${local.component}/rabbitmq_amqp_password"
    type = "String"
    value = "RoboShop@1"
  
}