data "aws_ami" "ubuntu" {

  most_recent = true

  owners = [
    "099720109477"
  ]

  filter {
    name = "name"

    values = [
      "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
    ]
  }

  filter {
    name = "virtualization-type"

    values = [
      "hvm"
    ]
  }
}

locals {
  common_tags = {
    Project   = var.project_name
    ManagedBy = "Terraform"
  }

frontend_user_data = <<-EOF
#!/bin/bash

apt-get update -y

apt-get install -y docker.io

systemctl enable --now docker

usermod -aG docker ubuntu

docker pull abhinavbabu33/cargotrack-frontend:latest

docker run -d \
  --name frontend \
  --restart unless-stopped \
  -p 80:80 \
  abhinavbabu33/cargotrack-frontend:latest
EOF

backend_user_data = <<-EOF
#!/bin/bash

apt-get update -y

apt-get install -y docker.io

systemctl enable --now docker

usermod -aG docker ubuntu

docker pull abhinavbabu33/cargotrack-backend:latest

docker run -d \
  --name backend \
  --restart unless-stopped \
  -p 4000:4000 \
  abhinavbabu33/cargotrack-backend:latest
EOF
}

resource "aws_lb" "external" {

  name               = "${var.project_name}-external-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [
    var.external_alb_sg_id
  ]

  subnets = var.public_subnet_ids

  tags = merge(
    local.common_tags,
    {
      Name = "${var.project_name}-external-alb"
    }
  )
}

resource "aws_lb" "internal" {

  name               = "${var.project_name}-internal-alb"
  internal           = true
  load_balancer_type = "application"

  security_groups = [
    var.internal_alb_sg_id
  ]

  subnets = var.web_subnet_ids

  tags = merge(
    local.common_tags,
    {
      Name = "${var.project_name}-internal-alb"
    }
  )
}

resource "aws_lb_target_group" "frontend" {

  name     = "${var.project_name}-frontend-tg"
  port     = 80
  protocol = "HTTP"

  vpc_id = var.vpc_id

  health_check {
    path = "/"
  }

  tags = local.common_tags
}

resource "aws_lb_target_group" "backend" {

  name     = "${var.project_name}-backend-tg"
  port     = 4000
  protocol = "HTTP"

  vpc_id = var.vpc_id

  health_check {
    path = "/api/health"
  }

  tags = local.common_tags
}

data "aws_iam_policy_document" "ec2_assume_role" {

  statement {

    actions = [
      "sts:AssumeRole"
    ]

    principals {

      type = "Service"

      identifiers = [
        "ec2.amazonaws.com"
      ]
    }
  }
}

resource "aws_iam_role" "ec2_role" {

  name = "${var.project_name}-ec2-role"

  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = local.common_tags
}


resource "aws_iam_role_policy_attachment" "ssm" {

  role = aws_iam_role.ec2_role.name

  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "cloudwatch" {

  role = aws_iam_role.ec2_role.name

  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_iam_instance_profile" "ec2_profile" {

  name = "${var.project_name}-instance-profile"

  role = aws_iam_role.ec2_role.name
}

resource "aws_launch_template" "frontend" {

  name_prefix = "${var.project_name}-frontend-"

  image_id = data.aws_ami.ubuntu.id

  instance_type = "t3.micro"

  vpc_security_group_ids = [
    var.frontend_sg_id
  ]

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

  user_data = base64encode(
    local.frontend_user_data
  )

  tag_specifications {

    resource_type = "instance"

    tags = merge(
      local.common_tags,
      {
        Name = "${var.project_name}-frontend"
      }
    )
  }
}

resource "aws_launch_template" "backend" {

  name_prefix = "${var.project_name}-backend-"

  image_id = data.aws_ami.ubuntu.id

  instance_type = "t3.micro"

  vpc_security_group_ids = [
    var.backend_sg_id
  ]

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

  user_data = base64encode(
    local.backend_user_data
  )

  tag_specifications {

    resource_type = "instance"

    tags = merge(
      local.common_tags,
      {
        Name = "${var.project_name}-backend"
      }
    )
  }
}






