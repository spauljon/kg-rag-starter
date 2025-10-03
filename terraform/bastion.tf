resource "aws_security_group" "bastion_ssh_sg" {
  name        = "${var.rag_name_prefix}-bastion-ssh-sg"
  description = "SSH bastion (22 from ssh_allowed_cidr)"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [
      var.ssh_allowed_cidr
    ]
  }

  egress {
    from_port = 0
    to_port   = 0
    protocol  = "-1"
    cidr_blocks = [
      "0.0.0.0/0"
    ]
    ipv6_cidr_blocks = [
      "::/0"
    ]
  }

  tags = {
    Name = "${var.rag_name_prefix}-bastion-ssh-sg"
  }
}

resource "aws_iam_role" "bastion_role" {
  name = "${var.rag_name_prefix}-bastion-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = {
        Service = "ec2.amazonaws.com"
      },
      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Name = "${var.rag_name_prefix}-bastion-role"
  }
}

resource "aws_iam_instance_profile" "bastion_profile" {
  name = "${var.rag_name_prefix}-bastion-profile"
  role = aws_iam_role.bastion_role.name
}

resource "aws_iam_role_policy" "bastion_neptunedata" {
  name = "${var.rag_name_prefix}-bastion-neptunedata"
  role = aws_iam_role.bastion_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid   = "NeptuneDataAPI",
        Effect: "Allow",
        Action: [
          "neptunedata:ExecuteOpenCypherQuery",
          "neptunedata:GetQueryStatus",
          "neptunedata:CancelQuery"
        ],
        Resource: "*"
      },
      {
        Sid   = "NeptuneDBDataAccess",
        Effect: "Allow",
        Action: [
          "neptune-db:ReadDataViaQuery",
          "neptune-db:WriteDataViaQuery",
          "neptune-db:DeleteDataViaQuery"
        ],
        Resource: "*"
      }
    ]
  })
}

resource "aws_instance" "bastion_ssh" {
  ami                         = data.aws_ami.al2023.id
  instance_type               = "t3.micro"
  subnet_id                   = local.primary_subnet_id
  associate_public_ip_address = true
  key_name                    = var.key_name
  vpc_security_group_ids      = [aws_security_group.bastion_ssh_sg.id]
  iam_instance_profile        = aws_iam_instance_profile.bastion_profile.name

  user_data = <<-BASH
    #!/usr/bin/bash
    dnf -y update
    dnf -y install bind-utils nmap-ncat
  BASH

  tags = { Name = "${var.rag_name_prefix}-bastion-ssh" }
}
output "bastion_ssh_public_ip" {
  value = aws_instance.bastion_ssh.public_ip
}
