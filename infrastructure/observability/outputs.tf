output "sns_topic_arn" {
  description = "SNS Topic ARN for alert routing"
  value       = aws_sns_topic.alerts.arn
}

output "dashboard_name" {
  description = "Centralized CloudWatch Dashboard name"
  value       = aws_cloudwatch_dashboard.main.dashboard_name
}

output "alarm_arns" {
  description = "List of configured CloudWatch metric alarm ARNs"
  value = [
    aws_cloudwatch_metric_alarm.asg_high_cpu.arn,
    aws_cloudwatch_metric_alarm.alb_5xx.arn,
    aws_cloudwatch_metric_alarm.alb_latency.arn,
    aws_cloudwatch_metric_alarm.unhealthy_hosts.arn,
    aws_cloudwatch_metric_alarm.db_high_cpu.arn
  ]
}
