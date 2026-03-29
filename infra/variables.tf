# Your variables here
variable "aws_region" {
  default = "us-west-2"
}

variable "vpc_cidr" {
  default = "10.0.0.0/16"
}

variable "subnet_cidr" {
  default = "10.0.1.0/24"
}

variable "az" {
  default = "us-west-2a"
}

variable "instance_type" {
  default = "t2.micro"
}

variable "key_name" {
  default = "assignment-key"
}

variable "my_ip" {
  default = "0.0.0.0/0"
}