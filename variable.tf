variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}


variable "availability_zone" {
  description = "availability zone"
  type        = string
  default     = "us-east-1a"
}

variable "my_ip" {
  description = "My IP address"
  type        = string
  default     = "203.0.113.10/32"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}


variable "public_subnet_cidr" {
  description = "Public subnet CIDR block"
  type        = string
  default     = "10.0.1.0/24"
}


variable "private_subnet_cidr_1" {
  description = "Private subnet CIDR block"
  type        = string
  default     = "10.0.2.0/24"
}


variable "private_subnet_cidr_2" {
  description = "Private subnet CIDR block"
  type        = string
  default     = "10.0.3.0/24"
}


variable "instance_type" {
  description = "Instance type"
  type        = string
  default     = "t2.micro"
}


variable "ami_id" {
  description = "AMI ID"
  type        = string
  default     = "ami-5a81a407b6dc40d3b"
}


variable "project_name" {
  description = "secure bank "
  type        = string
  default     = "seure bank"
}
