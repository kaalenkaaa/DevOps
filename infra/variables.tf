variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "subnet_cidr1" {
  type    = string
  default = "10.0.3.0/24"
}

variable "subnet_cidr2" {
  type    = string
  default = "10.0.2.0/24"
}


variable "az1" {
  type    = string
  default = "us-east-1a"
}

variable "az2" {
  type    = string
  default = "us-east-1b"
}

variable "instance_type" {
  type    = string
  default = "t3.small"
}

variable "key_name" {
  type    = string
  default = "assignment-key"
}

variable "my_ip" {
  type    = string
  default = "0.0.0.0/0"
}

variable "frontend_bucket_name" {
  type        = string
  description = "Globally unique S3 bucket name for the frontend static website"
}

variable "ec2_public_key" {
  type        = string
  description = "Public SSH key used by GitLab CI to connect to EC2"
}