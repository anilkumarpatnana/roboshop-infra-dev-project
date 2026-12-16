module "frontend" {

    source = "git::https://github.com/anilkumarpatnana/terraform-ec2-module.git?ref=main"
    project  = var.project
    environment = var.environment
    instance_name = local.component
    instance_type = var.instance_type
    vpc_security_group_ids = [local.frontend_sg_id]
    subnet_ids = [local.public_subnet_ids[0]]
    ami_id = local.ami_id

    ec2_tags = local.common_tags
  
}

resource "terraform_data" "bootstrap" {


 triggers_replace = [
        module.frontend.public_ip
 ]
 


 connection {
   type = "ssh"
   user = "ec2-user"
   password = "DevOps321"
   host = module.frontend.private_ip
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
 
}




