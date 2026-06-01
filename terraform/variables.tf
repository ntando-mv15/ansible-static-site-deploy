# AWS region to deploy into
variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

# IP range for the whole VPC (equivalent to Azure VNet address space)
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

# IP range for the subnet inside the VPC
variable "subnet_cidr" {
  description = "CIDR block for the subnet"
  type        = string
  default     = "10.0.1.0/24"
}

# List of VM names - one EC2 instance will be created per name
variable "vm_roles" {
  description = "List of VM role names - one EC2 instance will be created per role"
  type        = list(string)
  default     = ["web1", "web2", "web3", "web4"]
}

# EC2 instance type - t2.micro is free tier eligible (like Azure Standard_B1s)
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro" # free tier eligible - 750 hrs/month
}

# Ubuntu 22.04 LTS AMI ID for us-east-1

variable "ubuntu_ami" {
  description = "Ubuntu 22.04 LTS AMI ID (region-specific)"
  type        = string
  default     = "ami-0fc5d935ebf8bc3bc"
}


variable "key_pair_name" {
  default = "webapp-key"
}



