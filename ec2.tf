resource "aws_instance" "web1" {
  ami                         = "ami-0547ecbf0e9b4aeb5"
  instance_type               = var.my-instance-type
  subnet_id                   = "subnet-0122b15347958c57b"
  key_name                    = "LT3tierapplication"
  associate_public_ip_address = "true"
  vpc_security_group_ids      = ["sg-0e3625127b1a6358a"]

  tags = {
    Name = "web1"
  }
}
resource "aws_instance" "web2" {
  ami                         = "ami-0547ecbf0e9b4aeb5"
  instance_type               = var.my-instance-type
  subnet_id                   = "subnet-0122b15347958c57b"
  key_name                    = "LT3tierapplication"
  associate_public_ip_address = "true"
  vpc_security_group_ids      = ["sg-0e3625127b1a6358a"]

  tags = {
    Name = "web2"
  }
}

output "my_web1_public_ip" {
  value = aws_instance.web1.public_ip
}
output "my_web2_instance_id" {
  value = aws_instance.web2.id
}