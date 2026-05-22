data "terraform_remote_state" "foundation" {
  backend = "s3"
  config = {
    bucket = "acme-tfstate-333323340430"
    key    = "infra-foundation/dev/terraform.tfstate"
    region = "ap-northeast-2"
  }
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}
