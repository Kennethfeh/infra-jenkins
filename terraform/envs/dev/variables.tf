variable "region" {
  type    = string
  default = "ap-northeast-2"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "owner" {
  type = string
}

variable "name_prefix" {
  type    = string
  default = "jenkins"
}

variable "instance_type" {
  type    = string
  default = "t3.medium"
}

variable "data_volume_size_gb" {
  type    = number
  default = 50
}

variable "my_ip_cidr" {
  type        = string
  description = "Your home/office IP in CIDR form, e.g. 1.2.3.4/32. Used to lock down ALB ingress."
}

variable "github_repo" {
  type        = string
  description = "Format org/repo, used by Jenkins to clone. service-api by default."
  default     = "kennethfeh-platform/service-api"
}
