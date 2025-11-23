resource "aws_instance" "front-ec2" {
  ami           = var.ami
  instance_type = var.instance_type
  associate_public_ip_address = true
  vpc_security_group_ids = [aws_security_group.frontend_sg.id]
  key_name = aws_key_pair.ec2_key.key_name
  user_data = file("${path.module}/scripts/front-data.sh")
  subnet_id = aws_subnet.public_subnet.id

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
  }

  tags = {
    Name = "front-ec2"
  }
}