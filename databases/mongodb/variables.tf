variable "project" {

    type = string
  
}

variable "environment" {
  
  type = string

}

variable "ami_id" {

    type = string

  
}

variable "instance_name" {

    type = string
  
}

variable "subnet_ids" {
  
   type = list

}

variable "instance_type" {

    type = string
  
}

variable "vpc_security_group_ids" {

    type = list
  
}

variable "ec2_tags" {

    type  = map
  
}