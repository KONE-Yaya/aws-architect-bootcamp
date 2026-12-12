
output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}

output "availability_zones" {
  value = aws_subnet.public[*].availability_zone
}

output "ssm_endpoint_ids" {
  description = "Systems Manager VPC endpoint IDs"
  value = {
    for name, endpoint in aws_vpc_endpoint.ssm :
    name => endpoint.id
  }
}

output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer"
  value       = aws_lb.web.dns_name
}

output "alb_url" {
  description = "Public HTTP URL of the application"
  value       = "http://${aws_lb.web.dns_name}"
}

output "target_group_arn" {
  description = "ARN of the web Target Group"
  value       = aws_lb_target_group.web.arn
}

output "asg_name" {
  description = "Name of the web Auto Scaling Group"
  value       = aws_autoscaling_group.web.name
}

output "launch_template_id" {
  description = "ID of the EC2 Launch Template"
  value       = aws_launch_template.web.id
}