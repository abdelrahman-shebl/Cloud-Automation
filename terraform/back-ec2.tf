resource "aws_instance" "back-ec2" {
  ami           = var.ami
  instance_type = var.instance_type
  associate_public_ip_address = true
  subnet_id     = aws_subnet.public_subnet.id

  key_name = aws_key_pair.ec2_key.key_name
  
  vpc_security_group_ids = [aws_security_group.php_sg.id]

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
  }

  user_data = templatefile("${path.module}/scripts/back-data.sh", {
    db_host     = aws_db_instance.db.address
    db_name     = var.db_name
    db_user     = var.db_username
    db_password = var.db_password
  })
  depends_on = [aws_db_instance.db]
  tags = {
    Name = "back-ec2"
  }
}
