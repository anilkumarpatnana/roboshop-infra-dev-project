variable "project" {

    type = string

    default = "roboshop"

}

variable "environment" {

  type = string

      default = "dev"


}


variable "sg_names" {
  
  type = list(string)

  default = ["mongodb","mysql","redis","rabbitmq","catalogue","user","cart","shipping","payment","backend_alb","frontend","bastion","vpn","frontend_alb"]
  
}

variable "sg_tags" {

    type = map
    default = {}
}