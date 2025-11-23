# SNS Topic for CloudWatch Alarms
resource "aws_sns_topic" "cpu_alerts" {
  name         = "ec2-cpu-alerts"
  display_name = "EC2 CPU Utilization Alerts"

  tags = {
    Name = "cpu-alerts"
  }
}

# SNS Email Subscription
resource "aws_sns_topic_subscription" "cpu_alerts_email" {
  topic_arn = aws_sns_topic.cpu_alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email

  # Note: AWS will send a confirmation email that must be accepted
}
