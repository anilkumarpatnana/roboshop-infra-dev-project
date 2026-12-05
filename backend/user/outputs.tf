
output "private_ip" {

    value = module.user.private_ip
}

output "instance_id" {

    value = module.user.private_ip.instance_id
}


