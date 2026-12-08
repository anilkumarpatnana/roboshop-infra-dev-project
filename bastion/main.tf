module "bastion" {

    source = "git::https://github.com/anilkumarpatnana/terraform-ec2-module.git?ref=main"
    project  = var.project
    environment = var.environment
    instance_name = local.component
    instance_type = var.instance_type
    vpc_security_group_ids = [local.bastion_sg_id]
    subnet_ids = [local.public_subnet_ids]
    ami_id = local.ami_id

    ec2_tags = local.common_tags
    iam_instance_profile   = aws_iam_instance_profile.bastion.name


    root_block_device = {
    volume_type = "gp3"
    volume_size = 50
  }
  
}

resource "terraform_data" "bootstrap" {


 triggers_replace = [
        module.bastion.public_ip
 ]
 


 connection {
   type = "ssh"
   user = "ec2-user"
   password = "DevOps321"
   host = module.bastion.public_ip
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