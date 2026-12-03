output "environment" {
  value = var.environment
}

output "vpc_id" {
  value = aws_vpc.training.id
}

output "vpc_name" {
  value = aws_vpc.training.tags["Name"]
}

output "subnet_id" {
  value = aws_subnet.training.id
}

output "security_group_id" {
  value = aws_security_group.training.id
}

output "security_group_name" {
  value = aws_security_group.training.name
}
