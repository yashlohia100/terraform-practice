provider "aws" {
  region     = "us-east-1"
  access_key = "aaa"
  secret_key = "bbb"
}

resource "aws_vpc" "myapp_vpc" {
  cidr_block = "10.0.0.0/24"
}

resource "aws_s3_bucket" "terraform_state_bucket" {
  bucket = "myapp-terraform-state-bucket-1122"

  tags = {
    Terraform = "True"
  }
}

resource "aws_s3_bucket_versioning" "terraform_state_bucket_versioning" {
  bucket = aws_s3_bucket.terraform_state_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}
