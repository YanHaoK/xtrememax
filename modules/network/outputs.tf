output "vpc_id" {
  description = "VPC identifier."
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs, in stable AZ order."
  value       = [for subnet in aws_subnet.public : subnet.id]
}

output "app_subnet_ids" {
  description = "Private application subnet IDs."
  value       = [for subnet in aws_subnet.app : subnet.id]
}

output "data_subnet_ids" {
  description = "Isolated database and EFS subnet IDs."
  value       = [for subnet in aws_subnet.data : subnet.id]
}
