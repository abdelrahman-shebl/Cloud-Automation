output "front-ec2-ip" {
  value = aws_instance.front-ec2.public_ip
}

output "back-ec2-ip" {
  value = aws_instance.back-ec2.public_ip
}


output "alert_email" {
  value       = var.alert_email
  description = "Email address configured for alerts (check inbox for confirmation)"
}