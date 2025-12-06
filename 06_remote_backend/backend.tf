terraform {
  backend "s3" {
    bucket       = "myapp-terraform-state-bucket-1122"
    key          = "myapp/terraform.tfstate"
    region       = "us-east-1"
    access_key   = "aaa"
    secret_key   = "bbb"
    use_lockfile = true
  }
}
