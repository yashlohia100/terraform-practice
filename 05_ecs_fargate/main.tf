provider "aws" {
  region = var.aws_region
}

resource "aws_vpc" "myapp_vpc" {
  cidr_block = "10.0.0.0/16"

  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    "Name"      = "myapp_vpc"
    "Terraform" = "true"
  }
}

resource "aws_subnet" "myapp_subnet_public_a" {
  vpc_id                  = aws_vpc.myapp_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true

  tags = {
    "Name"      = "myapp_subnet_public_a"
    "Terraform" = "true"
  }
}

resource "aws_subnet" "myapp_subnet_public_b" {
  vpc_id                  = aws_vpc.myapp_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "${var.aws_region}b"
  map_public_ip_on_launch = true

  tags = {
    "Name"      = "myapp_subnet_public_b"
    "Terraform" = "true"
  }
}

resource "aws_internet_gateway" "myapp_igw" {
  vpc_id = aws_vpc.myapp_vpc.id

  tags = {
    "Name"      = "myapp_igw"
    "Terraform" = "true"
  }
}

resource "aws_default_route_table" "main_rtb" {
  default_route_table_id = aws_vpc.myapp_vpc.default_route_table_id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.myapp_igw.id
  }

  tags = {
    "Name"      = "main_rtb"
    "Terraform" = "true"
  }
}

resource "aws_security_group" "ecs_sg" {
  name        = "ecs_sg"
  description = "Allow HTTP inbound traffic"
  vpc_id      = aws_vpc.myapp_vpc.id

  tags = {
    "Name"      = "ecs_sg"
    "Terraform" = "true"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_http" {
  security_group_id = aws_security_group.ecs_sg.id
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
}

resource "aws_vpc_security_group_egress_rule" "allow_all" {
  security_group_id = aws_security_group.ecs_sg.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

