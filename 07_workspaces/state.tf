terraform {
  backend "s3" {
    bucket = "myapp-terraform-state-bucket-abcd"
    key    = "terraform.tfstate"
    region = "us-east-1"
  }
}
