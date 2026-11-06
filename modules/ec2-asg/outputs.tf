output "asg_name" {
  description = "Fleet identifier."
  value       = aws_autoscaling_group.web.name
}

output "launch_template_id" {
  description = "Launch template ID."
  value       = aws_launch_template.web.id
}

output "capacity" {
  description = "Configured fleet bounds and initial healthy-target requirement."
  value       = { minimum = aws_autoscaling_group.web.min_size, maximum = aws_autoscaling_group.web.max_size, healthy_targets = aws_autoscaling_group.web.min_elb_capacity }
}
output "cpu_alarms" {
  description = "CPU alarm contract for consumer verification."
  value       = { for key, alarm in aws_cloudwatch_metric_alarm.cpu : key => { threshold = alarm.threshold, period = alarm.period, evaluation_periods = alarm.evaluation_periods, comparison = alarm.comparison_operator, adjustment = aws_autoscaling_policy.cpu[key].scaling_adjustment } }
}
