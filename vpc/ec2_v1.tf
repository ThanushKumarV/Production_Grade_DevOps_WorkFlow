provider "aws"{
    region = "us-east-1"
}
resource "aws_instance" "demo" {
    ami = "ami-0ecb62995f68bb549"
    instance_type = "t2.micro"
    key_name = "ubuntu_test"
    vpc_security_group_ids = [aws_security_group.allow_ssh.id]
    subnet_id = aws_subnet.public_subnet.id
    for_each = toset(["jenkins-master", "build-slave", "ansible"])
   tags = {
     Name = "${each.key}"
   }
}
resource "aws_security_group" "allow_ssh" {
name        = "allow_ssh"
description = "Allow ssh traffic and all outbound traffic"
vpc_id = aws_vpc.vpc01.id


tags = {
    Name = "allow_ssh"
}
}

resource "aws_vpc_security_group_ingress_rule" "allow_ssh_ingress" {
security_group_id = aws_security_group.allow_ssh.id
cidr_ipv4         = "0.0.0.0/0"
#   cidr_blocks       =[0.0.0.0/0]
from_port         = 22
ip_protocol       = "tcp"
to_port           = 22
}
resource "aws_vpc_security_group_ingress_rule" "allow_jenkins_ingress" {
security_group_id = aws_security_group.allow_ssh.id
cidr_ipv4         = "0.0.0.0/0"
#   cidr_blocks       =[0.0.0.0/0]
from_port         = 8080
ip_protocol       = "tcp"
to_port           = 8080
}


resource "aws_vpc_security_group_egress_rule" "allow_ssh_egress" {
security_group_id = aws_security_group.allow_ssh.id
cidr_ipv4         = "0.0.0.0/0"
ip_protocol       = "-1" # semantically equivalent to all ports
}

#VPC Created here

#step 1
resource "aws_vpc" "vpc01" {
     cidr_block = "10.0.0.0/16"
     enable_dns_hostnames = true
     enable_dns_support   = true
     tags= {
        name ="demo-vpc"
     }
  
}

#step 2
resource "aws_subnet" "public_subnet" {
  vpc_id     = aws_vpc.vpc01.id
  cidr_block = "10.0.1.0/24"
  map_public_ip_on_launch = "true"
  availability_zone = "us-east-1a"

  tags = {
    Name = "public_subnet"
  }
}

resource "aws_subnet" "public_subnet1" {
  vpc_id     = aws_vpc.vpc01.id
  cidr_block = "10.0.2.0/24"
  map_public_ip_on_launch = "true"
  availability_zone = "us-east-1b"

  tags = {
    Name = "public_subnet"
  }
}

#step 3
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc01.id

  tags = {
    Name = "main"
  }
}

#step 4
resource "aws_route_table" "routetable" {
     vpc_id = aws_vpc.vpc01.id
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.igw.id
    }
    tags = {
      Name = "public-rt"
    }
}

#step 5
resource "aws_route_table_association" "a" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.routetable.id
}
resource "aws_route_table_association" "b" {
  subnet_id      = aws_subnet.public_subnet1.id
  route_table_id = aws_route_table.routetable.id
}
# module "sgs" {
#     source = "../sg_eks"
 #   vpc_id     =    aws_vpc.vpc01.id
# }

# module "eks" {
#        source = "../eks"
#        vpc_id     =     aws_vpc.vpc01.id
 #       subnet_ids = [aws_subnet.public_subnet.id,aws_subnet.public_subnet1.id]
  #      sg_ids = module.sgs.security_group_public
  # }
