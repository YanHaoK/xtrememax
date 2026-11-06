output "target_group_arn" {
  description = "Target group to attach to the fleet."
  value       = aws_lb_target_group.this.arn
}

output "listener_arn" {
  description = "HTTPS listener for caller-specific forwarding rules."
  value       = aws_lb_listener.https.arn
}

output "dns_name" {
  description = "Load-balancer DNS name."
  value       = aws_lb.this.dns_name
}

output "zone_id" {
  description = "Alias hosted-zone ID."
  value       = aws_lb.this.zone_id
}
