locals {
  formatted_name         = replace(var.project_name, "-", "_")
  az_count               = min(length(data.aws_availability_zones.azs.names), var.max_az)
  cloudwatch_log_name    = "/ecs/${local.formatted_name}"
  ecr_repository_name    = var.project_name
  api_key_ssm_param_name = "/${local.formatted_name}/api_key"
  ecr_pull_actions = [
    "ecr:BatchCheckLayerAvailability",
    "ecr:BatchGetImage",
    "ecr:GetDownloadUrlForLayer",
  ]
  allowed_account_principals = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
  static_secret_ssm_name     = "/${local.formatted_name}/static_secret"
  container_definitions = jsonencode([
    {
      name   = var.project_name
      image  = docker_registry_image.app.name
      cpu    = var.cpu
      memory = var.memory
      portMappings = [
        {
          name          = "${var.project_name}-${var.container_port}-tcp"
          containerPort = var.container_port
          hostPort      = var.container_port
          protocol      = "tcp"
          appProtocol   = "http"
        }
      ]
      healthCheck = {
        command = [
          "CMD-SHELL",
          "curl -I http://0.0.0.0:${var.container_port} || exit 1",
        ]
        interval    = 30
        timeout     = 5
        retries     = 3
        startPeriod = 30
      }
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = local.cloudwatch_log_name
          awslogs-region        = var.region
          awslogs-stream-prefix = "ecs"
        }
      }
      essential = true
      environment = [
        {
          name  = "NEXT_PUBLIC_WOODLAND_CREATURE"
          value = "badger"
        },
        {
          name  = "API_KEY_SSM_PARAM_NAME"
          value = local.api_key_ssm_param_name
        },
        {
          name  = "AWS_REGION"
          value = var.region
        },
        {
          name  = "HOSTNAME"
          value = "0.0.0.0"
        },
      ]
      secrets = [
        {
          name      = "STATIC_SECRET"
          valueFrom = aws_ssm_parameter.static_secret_ssm.arn
        }
      ]
      environmentFiles = []
      mountPoints      = []
      volumesFrom      = []
      ulimits          = []
    }
  ])
}
