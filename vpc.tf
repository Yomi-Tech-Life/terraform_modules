#1. vpc
resource "aws_vpc" "vpc1" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name       = "${var.client_name}-vpc"
    managed_by = "${var.managed_by}"
  }
}
#2. Internet Gateway
resource "aws_internet_gateway" "Igw1" {
  vpc_id = aws_vpc.vpc1.id
  tags = {
    Name       = "${var.client_name}-1gw1"
    managed_by = "${var.managed_by}"
  }
}

#3. Public Subnet 1

resource "aws_subnet" "pub_subnet1" {
  vpc_id     = aws_vpc.vpc1.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name       = "${var.client_name}-pub_subnet1"
    managed_by = "${var.managed_by}"
  }
}

#4. Private Subnet 1

resource "aws_subnet" "private_subnet1" {
  vpc_id     = aws_vpc.vpc1.id
  cidr_block = "10.0.2.0/24"

  tags = {
    Name       = "${var.client_name}-private_subnet1"
    managed_by = "${var.managed_by}"
  }
}
#5. Public Route Table 1

resource "aws_route_table" "pub_rt1" {
  vpc_id = aws_vpc.vpc1.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.Igw1.id
  }


  tags = {
    Name       = "${var.client_name}-pub_rt1"
    managed_by = "${var.managed_by}"
  }
}

#6. Private Route Table 1

resource "aws_route_table" "private_rt1" {
  vpc_id = aws_vpc.vpc1.id

  tags = {
    Name       = "${var.client_name}-private_rt1"
    managed_by = "${var.managed_by}"
  }
}

#7. Public Subnet 1 Association

resource "aws_route_table_association" "pubsub1_rt1" {
  subnet_id      = aws_subnet.pub_subnet1.id
  route_table_id = aws_route_table.pub_rt1.id
}

#8. Private Subnet 1 Association
resource "aws_route_table_association" "privatesub1_rt1" {
  subnet_id      = aws_subnet.private_subnet1.id
  route_table_id = aws_route_table.private_rt1.id
}
#9. Security Group 1

resource "aws_security_group" "sg1" {
  name = "${var.client_name}-sg1"
  # description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id = aws_vpc.vpc1.id

  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["105.127.11.112/32", aws_vpc.vpc1.cidr_block]
  }


  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]

  }

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name       = "${var.client_name}-sg1"
    managed_by = "${var.managed_by}"
  }
}
#10. Ec2 - web1

resource "aws_instance" "web3" {
  ami                         = "ami-0547ecbf0e9b4aeb5"
  instance_type               = var.my-instance-type
  subnet_id                   = aws_subnet.pub_subnet1.id
  key_name                    = "LT3tierapplication"
  associate_public_ip_address = "true"
  vpc_security_group_ids      = [aws_security_group.sg1.id]

  tags = {
    Name       = "${var.client_name}-web3"
    managed_by = "${var.managed_by}"
  }
}
#11. Ec2 - DB1

resource "aws_instance" "DB1" {
  ami           = "ami-0547ecbf0e9b4aeb5"
  instance_type = var.my-instance-type
  subnet_id     = aws_subnet.private_subnet1.id
  key_name      = "LT3tierapplication"

  vpc_security_group_ids = [aws_security_group.sg1.id]

  tags = {
    Name       = "${var.client_name}-DB1"
    managed_by = "${var.managed_by}"
  }
}

output "my_web3_public_ip" {
  value = aws_instance.web3.public_ip
}

output "my_web3_private_ip" {
  value = aws_instance.web3.private_ip
}

output "my_db1_private_ip" {
  value = aws_instance.DB1.private_ip
}