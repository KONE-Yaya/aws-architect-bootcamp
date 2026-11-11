
variable "aws_region" {
  description = "AWS region for the lab"
  type        = string
  default     = "eu-west-3"
}

variable "project_name" {
  description = "Prefix for AWS resource names"
  type        = string
  default     = "bootcamp-lab02"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.20.0.0/16"
}
