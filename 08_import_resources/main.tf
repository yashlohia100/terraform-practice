terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region  = "us-east-1"
  profile = "myapp-dev"
}

resource "aws_s3_bucket" "myapp_bucket" {
  bucket = "myapp-demo-bucket-111"
}
