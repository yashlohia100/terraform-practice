provider "aws" {
  region = var.aws_region
}

resource "aws_vpc" "myapp_vpc" {
  cidr_block = "10.0.0.0/16"

  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    "Name"      = "myapp_vpc"
    "Terraform" = "true"
  }
}

resource "aws_subnet" "myapp_subnet_public_a" {
  vpc_id                  = aws_vpc.myapp_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true

  tags = {
    "Name"      = "myapp_subnet_public_a"
    "Terraform" = "true"
  }
}

resource "aws_subnet" "myapp_subnet_public_b" {
  vpc_id                  = aws_vpc.myapp_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "${var.aws_region}b"
  map_public_ip_on_launch = true

  tags = {
    "Name"      = "myapp_subnet_public_b"
    "Terraform" = "true"
  }
}

resource "aws_internet_gateway" "myapp_igw" {
  vpc_id = aws_vpc.myapp_vpc.id

  tags = {
    "Name"      = "myapp_igw"
    "Terraform" = "true"
  }
}

resource "aws_default_route_table" "main_rtb" {
  default_route_table_id = aws_vpc.myapp_vpc.default_route_table_id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.myapp_igw.id
  }

  tags = {
    "Name"      = "main_rtb"
    "Terraform" = "true"
  }
}

resource "aws_security_group" "ecs_sg" {
  name        = "ecs_sg"
  description = "Allow HTTP inbound traffic"
  vpc_id      = aws_vpc.myapp_vpc.id

  tags = {
    "Name"      = "ecs_sg"
    "Terraform" = "true"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_http" {
  security_group_id = aws_security_group.ecs_sg.id
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "allow_node_port" {
  security_group_id = aws_security_group.ecs_sg.id
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 8000
  to_port           = 8000
}

resource "aws_vpc_security_group_egress_rule" "allow_all" {
  security_group_id = aws_security_group.ecs_sg.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_ecs_cluster" "myapp_cluster" {
  name = "myapp_cluster"

  tags = {
    "Name"      = "myapp_cluster"
    "Terraform" = "true"
  }
}

# IAM Role for ECS Task Execution
resource "aws_iam_role" "ecs_task_execution_role" {
  name = "ecsTaskExecutionRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Attach the Amazon ECS Task Execution Policy
resource "aws_iam_role_policy_attachment" "ecs_task_execution_role_policy" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# CloudWatch Log Group (for container logs)
resource "aws_cloudwatch_log_group" "ecs_log_group" {
  name              = "/ecs/myapp"
  retention_in_days = 3

  tags = {
    "Name"      = "ecs_log_group"
    "Terraform" = "true"
  }
}

# Task Definition
/*
resource "aws_ecs_task_definition" "nginx_task" {
  family                   = "nginx-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn

  container_definitions = jsonencode([
    {
      name      = "nginx"
      image     = "nginx:latest"
      essential = true
      portMappings = [
        {
          containerPort = 80
          hostPort      = 80
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.ecs_log_group.name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = "nginx"
        }
      }
    }
  ])

  tags = {
    "Name"      = "nginx_task"
    "Terraform" = "true"
  }
}
*/

resource "aws_ecs_task_definition" "node_app" {
  family                   = "node-app-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn

  container_definitions = jsonencode([
    {
      name      = "node-app"
      image     = "${aws_ecr_repository.node_app.repository_url}:latest"
      essential = true
      portMappings = [
        {
          containerPort = 8000
          hostPort      = 8000
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.ecs_log_group.name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = "node-app"
        }
      }
    }
  ])

  tags = {
    "Name"      = "node_app"
    "Terraform" = "true"
  }
}

resource "aws_lb" "myapp_alb" {
  name               = "myapp-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.ecs_sg.id]
  subnets            = [aws_subnet.myapp_subnet_public_a.id, aws_subnet.myapp_subnet_public_b.id]

  tags = {
    "Name"      = "myapp_alb"
    "Terraform" = "true"
  }
}

resource "aws_lb_target_group" "myapp_tg" {
  name        = "myapp-tg"
  port        = 8000
  protocol    = "HTTP"
  vpc_id      = aws_vpc.myapp_vpc.id
  target_type = "ip"

  health_check {
    path                = "/"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    "Name"      = "myapp_tg"
    "Terraform" = "true"
  }
}

resource "aws_lb_listener" "myapp_listener" {
  load_balancer_arn = aws_lb.myapp_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.myapp_tg.arn
  }
}

resource "aws_ecs_service" "node_app_service" {
  name            = "node-app-service"
  cluster         = aws_ecs_cluster.myapp_cluster.id
  task_definition = aws_ecs_task_definition.node_app.arn
  desired_count   = 2
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = [aws_subnet.myapp_subnet_public_a.id, aws_subnet.myapp_subnet_public_b.id]
    security_groups  = [aws_security_group.ecs_sg.id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.myapp_tg.arn
    container_name   = "node-app"
    container_port   = 8000
  }

  depends_on = [aws_lb_listener.myapp_listener]

  tags = {
    "Name"      = "node_app_service"
    "Terraform" = "true"
  }
}

output "alb_dns_name" {
  value       = aws_lb.myapp_alb.dns_name
  description = "The DNS name of the Application Load Balancer"
}

resource "aws_ecr_repository" "node_app" {
  name                 = "node-app"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    "Name"      = "node_app"
    "Terraform" = "true"
  }
}

resource "aws_appautoscaling_target" "ecs_target" {
  service_namespace  = "ecs"
  scalable_dimension = "ecs:service:DesiredCount"
  min_capacity       = 1
  max_capacity       = 5
  resource_id        = "service/${aws_ecs_cluster.myapp_cluster.name}/${aws_ecs_service.node_app_service.name}"
}

resource "aws_appautoscaling_policy" "ecs_target_tracking_policy" {
  name               = "ecs_target_tracking_policy"
  service_namespace  = aws_appautoscaling_target.ecs_target.service_namespace
  scalable_dimension = aws_appautoscaling_target.ecs_target.scalable_dimension
  resource_id        = aws_appautoscaling_target.ecs_target.resource_id
  policy_type        = "TargetTrackingScaling"

  target_tracking_scaling_policy_configuration {
    target_value = 50 # Maintain ~50% average CPU

    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }

    scale_in_cooldown  = 60 # seconds before scaling in again
    scale_out_cooldown = 60 # seconds before scaling out again
  }
}
