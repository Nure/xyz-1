output "instance_id" {
  description = "EC2 instance identifier"
  value       = aws_instance.server.id
}

output "private_ip" {
  description = "EC2 private IP address"
  value       = aws_instance.server.private_ip
}

output "security_group_id" {
  description = "Security group identifier"
  value       = aws_security_group.server.id
}
