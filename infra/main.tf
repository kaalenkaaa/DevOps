# Your code here
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# ---------- AMI ----------
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# ---------- VPC ----------
resource "aws_vpc" "assignment_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "assignment-vpc"
  }
}

# ---------- SUBNET ----------
resource "aws_subnet" "assignment_subnet" {
  vpc_id                  = aws_vpc.assignment_vpc.id
  cidr_block              = var.subnet_cidr
  availability_zone       = var.az
  map_public_ip_on_launch = true

  tags = {
    Name = "assignment-public-subnet"
  }
}

# ---------- INTERNET ----------
resource "aws_internet_gateway" "assignment_igw" {
  vpc_id = aws_vpc.assignment_vpc.id

  tags = {
    Name = "assignment-igw"
  }
}

resource "aws_route_table" "assignment_rt" {
  vpc_id = aws_vpc.assignment_vpc.id

  tags = {
    Name = "assignment-public-rt"
  }
}

resource "aws_route" "assignment_default" {
  route_table_id         = aws_route_table.assignment_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.assignment_igw.id
}

resource "aws_route_table_association" "assignment_assoc" {
  subnet_id      = aws_subnet.assignment_subnet.id
  route_table_id = aws_route_table.assignment_rt.id
}

# ---------- SECURITY ----------
resource "aws_security_group" "assignment_sg" {
  name   = "assignment-web-sg"
  vpc_id = aws_vpc.assignment_vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 4200
    to_port     = 4200
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "assignment-sg"
  }
}

# ---------- EC2 ----------
resource "aws_instance" "assignment_instance" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.assignment_subnet.id
  vpc_security_group_ids      = [aws_security_group.assignment_sg.id]
  key_name                    = var.key_name
  associate_public_ip_address = true

  user_data = file("${path.module}/userdata.sh")

  tags = {
    Name = "assignment-instance"
  }
}