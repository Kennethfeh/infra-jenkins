output "instance_id" {
  value = module.jenkins_controller.instance_id
}

output "alb_url" {
  value = module.jenkins_controller.alb_url
}

output "alb_dns" {
  value = module.jenkins_controller.alb_dns
}

output "config_bucket" {
  value = module.jenkins_controller.config_bucket
}

output "backup_bucket" {
  value = module.jenkins_controller.backup_bucket
}

output "agent_security_group_id" {
  value = module.jenkins_controller.agent_security_group_id
}

output "agent_subnet_ids" {
  value = module.jenkins_controller.agent_subnet_ids
}
