resource "aws_security_group" "frontend_sg" {
  name        = "frontend-sg"
  description = "Allow SSH, Uptime Kuma, and GitHub Actions"
  vpc_id = aws_vpc.main.id

  ingress {
    description = "SSH - for you and GitHub Actions"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Allow SSH from anywhere (you + GitHub)
  }

  ingress {
    description = "Uptime Kuma Web UI"
    from_port   = 3001
    to_port     = 3001
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Allow web access from anywhere
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]  # Allow all outbound traffic
  }

  tags = {
    Name = "frontend-sg"
  }
}