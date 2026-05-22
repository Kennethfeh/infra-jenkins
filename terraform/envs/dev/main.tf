module "jenkins_controller" {
  source = "../../modules/jenkins-controller"

  name                = "${var.name_prefix}-${var.environment}"
  vpc_id              = data.terraform_remote_state.foundation.outputs.vpc_id
  vpc_cidr            = data.terraform_remote_state.foundation.outputs.vpc_cidr_block
  private_subnet_ids  = data.terraform_remote_state.foundation.outputs.private_subnet_ids
  public_subnet_ids   = data.terraform_remote_state.foundation.outputs.public_subnet_ids
  ami_id              = data.aws_ami.ubuntu.id
  instance_type       = var.instance_type
  data_volume_size_gb = var.data_volume_size_gb
  my_ip_cidr          = var.my_ip_cidr
}
