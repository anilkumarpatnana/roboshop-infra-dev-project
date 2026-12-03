module "mongodb" {

    source = "git::https://github.com/anilkumarpatnana/terraform-ec2-module.git?ref=main"
    project  = var.project
    environment = var.environment
    instance_name = locals.common_name
    instance_type = var.instance_type
    vpc_security_group_ids = [locals.mongodb_sg_id]
    subnet_ids = [locals.db_subnet_ids]
    ami_id = locals.ami_id

    ec2_tags = local.common_tags
  
}

resource "terraform_data" "bootstrap" {


 triggers_replace = [
        module.mongodb.private_ip
 ]
 


 connection {
   type = "ssh"
   user = "ec2-user"
   password = "DevOps321"
   host = module.mongodb.private_ip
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