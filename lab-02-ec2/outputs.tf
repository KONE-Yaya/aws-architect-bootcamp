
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

output "ec2_instance_id" {
  description = "Private EC2 instance ID"
  value       = aws_instance.web.id
}

output "ec2_private_ip" {
  description = "Private EC2 IPv4 address"
  value       = aws_instance.web.private_ip
}

output "ssm_endpoint_ids" {
  description = "Systems Manager VPC endpoint IDs"
  value = {
    for name, endpoint in aws_vpc_endpoint.ssm :
    name => endpoint.id
  }
}
