# CloudWatch Alarms for EC2 CPU Utilization

# Backend EC2 CPU Alarm
resource "aws_cloudwatch_metric_alarm" "backend_cpu_high" {
  alarm_name          = "backend-ec2-cpu-high"
  alarm_description   = "Alert when Backend EC2 CPU utilization exceeds 50%"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300  # 5 minutes
  statistic           = "Average"
  threshold           = 50
  treat_missing_data  = "notBreaching"

  dimensions = {
    InstanceId = aws_instance.back-ec2.id
  }

  alarm_actions = [aws_sns_topic.cpu_alerts.arn]
  ok_actions    = [aws_sns_topic.cpu_alerts.arn]

  tags = {
    Name = "backend-cpu-alarm"
  }
}

# Frontend EC2 CPU Alarm
resource "aws_cloudwatch_metric_alarm" "frontend_cpu_high" {
  alarm_name          = "frontend-ec2-cpu-high"
  alarm_description   = "Alert when Frontend EC2 CPU utilization exceeds 50%"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60  
  statistic           = "Average"
  threshold           = 50
  treat_missing_data  = "notBreaching"

  dimensions = {
    InstanceId = aws_instance.front-ec2.id
  }

  alarm_actions = [aws_sns_topic.cpu_alerts.arn]
  ok_actions    = [aws_sns_topic.cpu_alerts.arn]

  tags = {
    Name = "frontend-cpu-alarm"
  }
}
