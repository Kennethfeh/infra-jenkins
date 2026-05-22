output "instance_id" {
  value = aws_instance.controller.id
}

output "alb_dns" {
  value = aws_lb.alb.dns_name
}

output "alb_url" {
  value = "https://${aws_lb.alb.dns_name}"
}

output "config_bucket" {
  value = aws_s3_bucket.config.id
}

output "backup_bucket" {
  value = aws_s3_bucket.backup.id
}

output "controller_security_group_id" {
  value = aws_security_group.controller.id
}

output "agent_security_group_id" {
  value = aws_security_group.agent.id
}

output "agent_subnet_ids" {
  value = var.private_subnet_ids
}
