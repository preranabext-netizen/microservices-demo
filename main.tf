terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

provider "aws" {
  region = "ap-southeast-2"
}

variable "my_ip" {
  description = "My public IP in CIDR format"
  type        = string
}

resource "aws_security_group" "boutique_sg" {
  name        = "terraform-boutique-sg"
  description = "Security group for Scenario 2"
  vpc_id      = "vpc-048a56782dd1da7da"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  ingress {
    description = "Online Boutique website"
    from_port   = 30080
    to_port     = 30080
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "boutique" {
  ami                         = "ami-08db530dfbc390a60"
  instance_type               = "t3.small"
  key_name                    = "boutique-key"
  subnet_id                   = "subnet-06b068654cdc5ab52"
  associate_public_ip_address = true

  vpc_security_group_ids = [
    aws_security_group.boutique_sg.id
  ]

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
    encrypted   = true
  }

  user_data = <<-EOF
    #!/bin/bash
    set -e
    apt-get update
    apt-get install -y git curl
    curl -sfL https://get.k3s.io -o /tmp/install-k3s.sh
    sh /tmp/install-k3s.sh
  EOF

  tags = {
    Name     = "online-boutique-terraform"
    Scenario = "2"
  }
}

output "public_ip" {
  value = aws_instance.boutique.public_ip
}
