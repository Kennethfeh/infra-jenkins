terraform {
  required_version = ">= 1.9.0"

  backend "s3" {
    bucket         = "acme-tfstate-333323340430"
    key            = "infra-jenkins/dev/terraform.tfstate"
    region         = "ap-northeast-2"
    dynamodb_table = "tfstate-lock"
    encrypt        = true

  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.70"

    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"

    }
  }
}
