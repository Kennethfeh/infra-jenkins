provider "aws" {
  region = var.region

  default_tags {
    tags = {
      ManagedBy   = "terraform"
      Repo        = "infra-jenkins"
      Environment = var.environment
      Owner       = var.owner
    }
  }
}
data "aws_caller_identity" "current" {}
