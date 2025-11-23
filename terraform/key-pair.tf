resource "aws_key_pair" "ec2_key" {
  key_name   = "existing-key"
  public_key = file("keys/key.pub")  
}
