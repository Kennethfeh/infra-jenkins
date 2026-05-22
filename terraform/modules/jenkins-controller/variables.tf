variable "name" {
  type        = string
  description = "Base name used to derive resource names (e.g., 'jenkins-dev')."
}

variable "vpc_id" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "my_ip_cidr" {
  type        = string
  description = "Operator IP in CIDR form. Used for ALB ingress."
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "Private subnet IDs. Controller is placed in the first one."
}

variable "public_subnet_ids" {
  type        = list(string)
  description = "Public subnet IDs for the ALB."
}

variable "ami_id" {
  type        = string
  description = "AMI for the controller. Looked up upstream so we don't hardcode it."
}

variable "instance_type" {
  type    = string
  default = "t3.medium"
}

variable "data_volume_size_gb" {
  type    = number
  default = 50
}
