# EC2 Launch Template

resource "aws_launch_template" "web" {
  name_prefix   = "${var.project_name}-lt-"
  image_id      = data.aws_ami.amazon_linux_2023.id
  instance_type = "t3.micro"

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2.name
  }

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [aws_security_group.ec2.id]
    delete_on_termination       = true
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = 8
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  }

  user_data = filebase64("${path.module}/scripts/user-data-bootstrap.sh")

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name        = "${var.project_name}-asg-web"
      Project     = "AWSBootcamp"
      Environment = "lab"
      ManagedBy   = "Terraform"
      Lab         = "02"
    }
  }

  tag_specifications {
    resource_type = "volume"

    tags = {
      Project     = "AWSBootcamp"
      Environment = "lab"
      ManagedBy   = "Terraform"
      Lab         = "02"
    }
  }

  tags = {
    Name = "${var.project_name}-lt"
  }
}

# Auto Scaling Group

resource "aws_autoscaling_group" "web" {
  name = "${var.project_name}-asg"

  min_size         = 2
  desired_capacity = 2
  max_size         = 4

  vpc_zone_identifier = aws_subnet.private[*].id

  health_check_type         = "ELB"
  health_check_grace_period = 300

  target_group_arns = [aws_lb_target_group.web.arn]

  launch_template {
    id      = aws_launch_template.web.id
    version = tostring(aws_launch_template.web.latest_version)
  }

  lifecycle {
    ignore_changes = [desired_capacity]
  }

  tag {
    key                 = "Name"
    value               = "${var.project_name}-asg-web"
    propagate_at_launch = true
  }

  tag {
    key                 = "Project"
    value               = "AWSBootcamp"
    propagate_at_launch = true
  }

  depends_on = [
    aws_iam_role_policy_attachment.ssm_core,
    aws_vpc_endpoint.ssm,
    aws_lb_listener.http,
    aws_vpc_security_group_ingress_rule.ec2_from_alb,
    aws_vpc_security_group_egress_rule.alb_to_ec2
  ]
}