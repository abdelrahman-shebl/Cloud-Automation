variable "region" {
  default = "us-east-1"
}
variable "instance_type" {
   default = "t3.micro"
}

variable "ami" {
  default = "ami-03deb8c961063af8c"  # Ubuntu 22.04 LTS (updated 2025-11-22)
}

variable "db_username" {
  default = "root"
}

variable "db_name" {
  default = "mydb"
}

variable "db_password" {
  default = "foobarbaz"
}

variable "alert_email" {
  description = "Email address to receive CloudWatch alerts"
  type        = string
  default     = "sheblabdo00@gmail.com"  # Update this with your actual email
}