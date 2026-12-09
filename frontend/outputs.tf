
output "public_ip" {

    value = module.frontend.public_ip
}

output "instance_id" {

    value = module.frontend.instance_id
}

output "component" {

    value = local.component
  
}


