variable "aws_region" {
  description = "aws region"
  type        = string
}

variable "aws_profile" {
  description = "aws profile"
  type        = string
}

variable "vpc_cidr_block" {
  description = "vpc_cidr_block"
  type        = string
}

variable "subnet_cidr_block" {
  description = "subnet_cidr_block"
  type        = string
}

variable "ec2_instance_type" {
  description = "ec2_instance_type"
  type        = string
}
