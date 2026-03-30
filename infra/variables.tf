variable "aws_region" {
  type    = string
  default = "us-east-1"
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
  default = "us-east-1a"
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

# variable "frontend_bucket_name" {
#   type        = string
#   description = "Globally unique S3 bucket name for the frontend static website"
# }
variable "frontend_bucket_name" {
  type    = string
  default = "assignment-frontend"
}


variable "gitlab_username" {
  type        = string
  description = "GitLab username or deploy token username"
}

variable "gitlab_token" {
  type        = string
  description = "GitLab Personal Access Token or Deploy Token"
  sensitive   = true
}

variable "image_tag" {
  type        = string
  description = "Docker image tag (commit SHA or latest)"
  default     = "latest"
}