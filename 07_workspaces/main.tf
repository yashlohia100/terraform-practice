provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile
}

# Create a VPC in each environment
resource "aws_vpc" "myapp_vpc" {
  cidr_block = var.vpc_cidr_block

  tags = {
    "Terraform"   = "True"
    "Environment" = terraform.workspace
    "Name"        = "myapp_vpc_${terraform.workspace}"
  }
}

# Create Subnet in each environment
resource "aws_subnet" "myapp_subnet" {
  vpc_id     = aws_vpc.myapp_vpc.id
  cidr_block = var.subnet_cidr_block

  tags = {
    "Terraform"   = "True"
    "Environment" = terraform.workspace
    "Name"        = "myapp_subnet_${terraform.workspace}"
  }
}
/*
# Create S3 bucket in each environment
resource "aws_s3_bucket" "myapp_bucket" {
  bucket = "myapp-bucket-abcd-${terraform.workspace}"

  tags = {
    "Terraform"   = "True"
    "Environment" = terraform.workspace
  }
}

# Create an EC2 instance in each environment
resource "aws_instance" "myapp_ec2_instance" {
  ami           = "ami-0fa3fe0fa7920f68e"
  instance_type = var.ec2_instance_type

  tags = {
    "Terraform"   = "True"
    "Environment" = terraform.workspace
    "Name"        = "myapp_ec2_instance_${terraform.workspace}"
  }
}
*/
# Create SQS queue in prod environment only
resource "aws_sqs_queue" "myapp_sqs_queue" {
  count = terraform.workspace == "prod" ? 1 : 0
  name  = "myapp-sqs-queue-${terraform.workspace}"

  tags = {
    "Terraform"   = "True"
    "Environment" = terraform.workspace
  }
}
