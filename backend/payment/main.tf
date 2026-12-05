module "payment" {

    source = "git::https://github.com/anilkumarpatnana/terraform-ec2-module.git?ref=main"
    project  = var.project
    environment = var.environment
    instance_name = local.component
    instance_type = var.instance_type
    vpc_security_group_ids = [local.payment_sg_id]
    subnet_ids = [local.private_subnet_ids]
    ami_id = local.ami_id
    iam_instance_profile = aws_iam_instance_profile.payment_ec2_profile.name

    ec2_tags = local.common_tags
  
}

resource "terraform_data" "bootstrap" {


 triggers_replace = [
        module.payment.private_ip
 ]
 


 connection {
   type = "ssh"
   user = "ec2-user"
   password = "DevOps321"
   host = module.payment.private_ip
 }

 provisioner "file" {

    source = "${path.module}/bootstrap.sh"
    destination = "/tmp/bootstrap.sh"
   
 }

 provisioner "remote-exec" {

    inline = [ 
        "chmod +x /tmp/bootstrap.sh",
        "sudo sh /tmp/bootstrap.sh"
     ]
   
 }


depends_on = [ aws_route53_record.main ]


  
}


resource "aws_route53_record" "main" {

    name = "${local.component}-${var.environment}.${local.domain_name}"
    type = "A"
    zone_id = local.zone_id
    records = [module.payment.private_ip]
    ttl = 1
}

# resource "aws_ssm_parameter" "payment_db_user" {

#     name ="/${var.project}/${var.environment}/${local.component}/payment_db_user"
#     type = "String"
#     value = "payment"
  
# }

# resource "aws_ssm_parameter" "payment_db_password" {

#     name ="/${var.project}/${var.environment}/${local.component}/payment_db_password"
#     type = "String"
#     value = "RoboShop@1"
  
# }