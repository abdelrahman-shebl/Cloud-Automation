# Security Group for PHP/Web Applications
resource "aws_security_group" "php_sg" {
  vpc_id = aws_vpc.main.id
  name        = "php-sg"
  description = "Allow HTTP, HTTPS, and SSH for PHP applications"

  ingress {
    description = "Laravel App"
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Allow Laravel access from anywhere
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Allow HTTPS from anywhere
  }

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Allow SSH from anywhere
  }

  # # Common PHP/Web ports
  # ingress {
  #   description = "MySQL"
  #   from_port   = 3306
  #   to_port     = 3306
  #   protocol    = "tcp"
  #   cidr_blocks = ["10.0.1.0/24"]  # Allow MySQL access
  # }

  # ingress {
  #   description = "Redis"
  #   from_port   = 6379
  #   to_port     = 6379
  #   protocol    = "tcp"
  #   cidr_blocks = ["0.0.0.0/0"]  # Allow Redis access
  # }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]  # Allow all outbound traffic
  }

  tags = {
    Name = "php-sg"
  }
}