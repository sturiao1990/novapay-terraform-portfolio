resource "aws_security_group" "legacy" {
  name        = "novapay-legacy-sg"
  description = "payouts server (old)"
  vpc_id      = "vpc-066c8254d1d120dd2"

  # The old ssh (22) and admin (8081) rules open to 0.0.0.0/0 were removed. With inline rules, an empty
  # list is required so Terraform actually removes them instead of ignoring ingress.
  ingress = []

  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name         = "novapay-legacy-sg"
    "managed-by" = "terraform"
  }
}

resource "aws_instance" "payouts_legacy" {
  ami                    = "ami-0a4f5cb3e01fbae04"
  instance_type          = "t4g.micro"
  subnet_id              = "subnet-084d8bf0a13839861"
  vpc_security_group_ids = [aws_security_group.legacy.id]
  iam_instance_profile   = "NovaPayStackProfile-legacy"
  private_ip             = "10.42.1.23"
  monitoring             = false
  ebs_optimized          = false

  disable_api_termination              = false
  disable_api_stop                     = false
  instance_initiated_shutdown_behavior = "stop"

  credit_specification {
    cpu_credits = "unlimited"
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
    http_protocol_ipv6          = "disabled"
    instance_metadata_tags      = "disabled"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 8
    iops                  = 3000
    throughput            = 125
    encrypted             = false
    delete_on_termination = true
    # default_tags are not applied to root_block_device tags, so project=novapay is set explicitly
    # (it already exists on the real root volume).
    tags = {
      Name         = "novapay-payouts-legacy-root"
      "managed-by" = "terraform"
      project      = "novapay"
    }
  }

  tags = {
    Name         = "novapay-payouts-legacy"
    "managed-by" = "terraform"
  }

  lifecycle {
    # The existing bootstrap user data holds a plaintext credential. It must not be copied into git,
    # and any change to user_data would stop/replace the payouts server. So Terraform leaves it alone.
    ignore_changes = [user_data, user_data_base64]
  }
}

resource "aws_ebs_volume" "payouts_data_old" {
  availability_zone = "us-east-1a"
  size              = 30
  type              = "gp3"
  iops              = 3000
  throughput        = 125
  encrypted         = false

  tags = {
    Name         = "novapay-payouts-data-old"
    "managed-by" = "terraform"
  }
}

# Bring the existing hand-made resources under Terraform without recreating them.
import {
  to = aws_security_group.legacy
  id = "XYZ"
}

import {
  to = aws_instance.payouts_legacy
  id = "XYZ"
}

import {
  to = aws_ebs_volume.payouts_data_old
  id = "XYZ"
}
