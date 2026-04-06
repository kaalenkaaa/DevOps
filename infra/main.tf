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
  }
}

provider "aws" {
  region = var.aws_region
}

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

resource "aws_key_pair" "assignment_key" {
  key_name   = var.key_name
  public_key = var.ec2_public_key
}

resource "aws_vpc" "assignment_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "assignment-vpc"
  }
}

resource "aws_subnet" "assignment_subnet_a" {
  vpc_id                  = aws_vpc.assignment_vpc.id
  cidr_block              = var.subnet_cidr1
  availability_zone       = var.az1
  map_public_ip_on_launch = true

  tags = {
    Name = "assignment-public-subnet1"
  }
}

resource "aws_instance" "deploy" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.instance_type
  subnet_id     = aws_subnet.assignment_subnet_a.id

  key_name               = aws_key_pair.assignment_key.key_name
  vpc_security_group_ids = [aws_security_group.assignment_sg.id]

  user_data = file("${path.module}/userdata.sh")

  tags = {
    Name = "deploy-instance"
  }
}

resource "aws_subnet" "assignment_subnet_b" {
  vpc_id                  = aws_vpc.assignment_vpc.id
  cidr_block              = var.subnet_cidr2
  availability_zone       = var.az2
  map_public_ip_on_launch = true

  tags = {
    Name = "assignment-public-subnet2"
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
  for_each = {
    subnet_a = aws_subnet.assignment_subnet_a.id
    subnet_b = aws_subnet.assignment_subnet_b.id
  }

  subnet_id      = each.value
  route_table_id = aws_route_table.assignment_rt.id
}



resource "aws_security_group" "alb_sg" {
  name   = "alb-sg"
  vpc_id = aws_vpc.assignment_vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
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
    # cidr_blocks = ["0.0.0.0/0"]
    security_groups = [aws_security_group.alb_sg.id]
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

# resource "aws_instance" "assignment_instance" {
#   ami                         = data.aws_ami.ubuntu.id
#   instance_type               = var.instance_type
#   subnet_id                   = aws_subnet.assignment_subnet.id
#   vpc_security_group_ids      = [aws_security_group.assignment_sg.id]
#   key_name                    = aws_key_pair.assignment_key.key_name
#   associate_public_ip_address = true
#   user_data                   = file("${path.module}/userdata.sh")
#   user_data_replace_on_change = true
#
#   tags = {
#     Name = "assignment-instance"
#   }
# }

resource "aws_launch_template" "backend" {
  name_prefix   = "backend-template"
  image_id      = data.aws_ami.ubuntu.id
  instance_type = var.instance_type

  key_name = aws_key_pair.assignment_key.key_name

  user_data = base64encode(file("${path.module}/userdata.sh"))

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [aws_security_group.assignment_sg.id]
  }
}

resource "aws_lb_target_group" "backend" {
  name     = "backend-tg"
  port     = 8000
  protocol = "HTTP"
  vpc_id   = aws_vpc.assignment_vpc.id

  health_check {
    path                = "/api/goals"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

resource "aws_lb_target_group_attachment" "deploy_instance" {
  target_group_arn = aws_lb_target_group.backend.arn
  target_id        = aws_instance.deploy.id
  port             = 8000
}

resource "aws_lb" "backend" {
  name               = "backend-alb"
  load_balancer_type = "application"
  subnets            = [aws_subnet.assignment_subnet_a.id, aws_subnet.assignment_subnet_b.id]
  security_groups    = [aws_security_group.alb_sg.id]
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.backend.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.backend.arn
  }
}

resource "aws_autoscaling_group" "backend" {
  desired_capacity = 2
  min_size         = 2
  max_size         = 4

  vpc_zone_identifier = [
    aws_subnet.assignment_subnet_a.id,
    aws_subnet.assignment_subnet_b.id
  ]
  launch_template {
    id      = aws_launch_template.backend.id
    version = "$Latest"
  }

  target_group_arns = [aws_lb_target_group.backend.arn]

  health_check_type = "ELB"
}

resource "aws_autoscaling_policy" "cpu_scale_up" {
  name                   = "scale-up"
  scaling_adjustment     = 1
  adjustment_type        = "ChangeInCapacity"
  autoscaling_group_name = aws_autoscaling_group.backend.name
}

resource "aws_s3_bucket" "frontend_bucket" {
  bucket = var.frontend_bucket_name

  tags = {
    Name = "assignment-frontend-bucket"
  }
}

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