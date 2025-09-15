terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

resource "aws_security_group" "web" {
  name        = "allow_web_traffic"
  description = "Allow web inbound traffic"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

}


resource "aws_ecs_cluster" "api_cluster" {
  name = "api-students-cluster"
}

resource "aws_ecs_task_definition" "api_task" {
  family                   = "api-students-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = "arn:aws:iam::630273685312:role/LabRole"
  task_role_arn            = "arn:aws:iam::630273685312:role/LabRole"

  container_definitions = jsonencode([
    {
      name      = "api-students"
      image     = "630273685312.dkr.ecr.us-east-1.amazonaws.com/api-students:latest"
      essential = true
      portMappings = [
        {
          containerPort = 3000
          hostPort      = 3000
          protocol      = "tcp"
        }
      ]
    }
  ])
}


resource "aws_ecs_service" "api_service" {
  name                 = "api-students-service"
  cluster              = aws_ecs_cluster.api_cluster.id
  task_definition      = aws_ecs_task_definition.api_task.arn
  desired_count        = 1
  launch_type          = "FARGATE"
  force_new_deployment = true

  network_configuration {
    subnets          = ["subnet-09a0d25bfd8fb1cec", "subnet-0d50da2c56a0fce2d"]
    assign_public_ip = true
    security_groups  = [aws_security_group.web.id]
  }
}

# resource "aws_instance" "MV_TI" {
#   ami             = "ami-08d434e92c0cfa0c0"
#   instance_type   = "t2.micro"
#   security_groups = [aws_security_group.web.name]

#   tags = {
#     Name = "MV_TI"
#   }

#   user_data = <<-EOF
#   #!/bin/bash
#   set -e  # detiene si algo falla

#   apt-get update -y
#   apt-get upgrade -y
#   apt-get install -y curl git

#   curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
#   apt-get install -y nodejs

#   cd /home/ubuntu
#   git clone https://github.com/FaridAquino/API-con-Node-js.git
#   cd API-con-Node-js

#   npm install

#   nohup node index.js > /home/ubuntu/app.log 2>&1 &
#   EOF
# }



