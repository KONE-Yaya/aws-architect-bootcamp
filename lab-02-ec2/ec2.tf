# Security groups

resource "aws_security_group" "ec2" {
  name_prefix = "${var.project_name}-ec2-"
  description = "Private application server"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-ec2-sg"
  }
}

resource "aws_security_group" "ssm_endpoints" {
  name_prefix = "${var.project_name}-ssm-"
  description = "Allow HTTPS from private EC2 to SSM endpoints"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-ssm-endpoints-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "ssm_https" {
  security_group_id            = aws_security_group.ssm_endpoints.id
  referenced_security_group_id = aws_security_group.ec2.id

  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443
}

resource "aws_vpc_security_group_egress_rule" "ec2_to_ssm" {
  security_group_id            = aws_security_group.ec2.id
  referenced_security_group_id = aws_security_group.ssm_endpoints.id

  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443
}

# IAM Role

data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ec2_ssm" {
  name               = "${var.project_name}-ec2-ssm-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = {
    Name = "${var.project_name}-ec2-ssm-role"
  }
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.ec2_ssm.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2" {
  name = "${var.project_name}-instance-profile"
  role = aws_iam_role.ec2_ssm.name
}

# VPC Endpoints Systems Manager

resource "aws_vpc_endpoint" "ssm" {
  for_each = toset(["ssm", "ssmmessages"])

  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${var.aws_region}.${each.key}"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids = [
    aws_subnet.private[0].id
  ]

  security_group_ids = [
    aws_security_group.ssm_endpoints.id
  ]

  tags = {
    Name = "${var.project_name}-${each.key}-endpoint"
  }
}

# EC2 with user_data(bootstrap data)

data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-6.1-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "web" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.private[0].id
  vpc_security_group_ids = [aws_security_group.ec2.id]

  associate_public_ip_address = false
  iam_instance_profile        = aws_iam_instance_profile.ec2.name

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 8
    encrypted   = true
  }

  user_data = <<-EOF
    #!/bin/bash
    set -eux

    mkdir -p /opt/bootcamp

    cat > /opt/bootcamp/index.html <<'HTML'
    <!DOCTYPE html>
    <html>
      <head><title>AWS Bootcamp</title></head>
      <body>
        <h1>AWS Bootcamp - Lab 02</h1>
        <p>Private EC2 running on Amazon Linux 2023</p>
      </body>
    </html>
    HTML

    cat > /etc/systemd/system/bootcamp-web.service <<'SERVICE'
    [Unit]
    Description=AWS Bootcamp Demo Web Server
    After=network.target

    [Service]
    Type=simple
    ExecStart=/usr/bin/python3 -m http.server 8080 --bind 0.0.0.0 --directory /opt/bootcamp
    Restart=always
    User=nobody

    [Install]
    WantedBy=multi-user.target
    SERVICE

    systemctl daemon-reload
    systemctl enable --now bootcamp-web.service
  EOF

  tags = {
    Name = "${var.project_name}-web-01"
    Role = "web"
  }

  depends_on = [
    aws_iam_role_policy_attachment.ssm_core,
    aws_vpc_endpoint.ssm
  ]
}
