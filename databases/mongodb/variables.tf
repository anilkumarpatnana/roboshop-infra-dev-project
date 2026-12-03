variable "project" {

    type = string

    default = "roboshop"
  
}

variable "environment" {
  
  type = string

  default = "dev"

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
  
   default = "t3.micro"
}

variable "vpc_security_group_ids" {

    type = list
  
}

variable "ec2_tags" {

    type  = map
  
}