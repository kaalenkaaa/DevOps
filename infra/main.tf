terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}



provider "aws" {
  region = var.aws_region
}

# data "aws_ami" "ubuntu" {
#   most_recent = true
#   owners      = ["099720109477"]
#
#   filter {
#     name   = "name"
#     values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
#   }
#
#   filter {
#     name   = "virtualization-type"
#     values = ["hvm"]
#   }
# }

resource "tls_private_key" "assignment_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "random_id" "suffix" {
  byte_length = 2
}

resource "aws_key_pair" "assignment_key" {
  key_name   = "${var.key_name}-${random_id.suffix.hex}"
  public_key = tls_private_key.assignment_key.public_key_openssh
}

# resource "aws_key_pair" "assignment_key" {
#   key_name   = var.key_name
#   public_key = tls_private_key.assignment_key.public_key_openssh
# }

# resource "local_sensitive_file" "assignment_pem" {
#   filename        = "${path.module}/${var.key_name}.pem"
#   content         = tls_private_key.assignment_key.private_key_pem
#   file_permission = "0400"
# }

resource "aws_vpc" "assignment_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "assignment-vpc"
  }
}

resource "aws_subnet" "assignment_subnet" {
  vpc_id                  = aws_vpc.assignment_vpc.id
  cidr_block              = var.subnet_cidr
  availability_zone       = var.az
  map_public_ip_on_launch = true

  tags = {
    Name = "assignment-public-subnet"
  }
}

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

resource "aws_security_group" "assignment_sg" {
  name        = "assignment-web-sg"
  description = "Security group for NSS thermometer EC2"
  vpc_id      = aws_vpc.assignment_vpc.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Frontend alt port"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Backend API"
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH"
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

  tags = {
    Name = "assignment-sg"
  }
}

resource "aws_instance" "assignment_instance" {
  ami                         = "ami-0c02fb55956c7d316"
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.assignment_subnet.id
  vpc_security_group_ids      = [aws_security_group.assignment_sg.id]
  key_name                    = aws_key_pair.assignment_key.key_name
  associate_public_ip_address = true

  user_data = templatefile("${path.module}/userdata.sh", {
    gitlab_username = var.gitlab_username
    gitlab_token    = var.gitlab_token
    image_tag       = var.image_tag
  })


  tags = {
    Name = "assignment-instance"
  }
}

resource "aws_s3_bucket" "frontend_bucket" {
  bucket = "${var.frontend_bucket_name}-${random_id.suffix.hex}"

  tags = {
    Name = "assignment-frontend-bucket"
  }
}

# resource "aws_s3_bucket" "frontend_bucket" {
#   bucket = var.frontend_bucket_name
#
#   tags = {
#     Name = "assignment-frontend-bucket"
#   }
# }

resource "aws_s3_bucket_ownership_controls" "frontend_bucket_ownership" {
  bucket = aws_s3_bucket.frontend_bucket.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_public_access_block" "frontend_bucket_public_access" {
  bucket = aws_s3_bucket.frontend_bucket.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_website_configuration" "frontend_bucket_website" {
  bucket = aws_s3_bucket.frontend_bucket.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "index.html"
  }
}

resource "aws_s3_bucket_policy" "frontend_bucket_policy" {
  bucket = aws_s3_bucket.frontend_bucket.id

  depends_on = [
    aws_s3_bucket_public_access_block.frontend_bucket_public_access
  ]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.frontend_bucket.arn}/*"
      }
    ]
  })
}