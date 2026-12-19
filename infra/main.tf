# Use the existing default VPC to focus on Terraform collaboration.
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# AWS-maintained Amazon Linux 2023 x86_64 AMI.
# A production project should generally pin a verified AMI.
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# Intentionally isolated instance for an infrastructure-only lab.
resource "aws_security_group" "server" {
  name_prefix = "${var.project_name}-"
  description = "Isolated security group for the Terraform lab"
  vpc_id      = data.aws_vpc.default.id

  ingress = []
  egress  = []
}

resource "aws_instance" "server" {
  ami           = data.aws_ssm_parameter.al2023.value
  instance_type = var.instance_type

  subnet_id                   = sort(data.aws_subnets.default.ids)[0]
  associate_public_ip_address = false

  vpc_security_group_ids = [
    aws_security_group.server.id
  ]

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_size           = 8
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  tags = {
    Name = var.instance_name
  }
}
