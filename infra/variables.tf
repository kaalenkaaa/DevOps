variable "aws_region" {
  type    = string
  default = "us-west-2"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "subnet_cidr" {
  type    = string
  default = "10.0.1.0/24"
}

variable "az" {
  type    = string
  default = "us-west-2a"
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

variable "gitlab_ssh_private_key_path" {
  type        = string
  description = "Path to the local SSH private key that can clone the GitLab repo"
  default     = "~/.ssh/id_ed25519"
}