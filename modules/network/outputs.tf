output "vpc_id" {
  description = "VPC identifier."
  value       = aws_vpc.this.id
}

output "subnet_ids" {
  description = "Subnet IDs by caller-provided key."
  value       = { for key, subnet in aws_subnet.this : key => subnet.id }
}

output "subnet_cidrs" {
  description = "Subnet CIDRs by key."
  value       = { for key, subnet in aws_subnet.this : key => subnet.cidr_block }
}

output "route_table_ids" {
  description = "Route-table IDs by key."
  value       = { for key, table in aws_route_table.this : key => table.id }
}
