# fargate-nextjs-webapp

Next.js app deployed to ECS Fargate with Terraform. The Terraform in `tf/` also builds the image, pushes it to ECR, and updates the ECS task definition.

## Local app

```sh
npm i
npm run build
npm run start
```

## Layout

- `/app` frontend code
- `/pages` routes and page handlers
- `/tf` AWS and ECS infrastructure

## Terraform workflow

- Run from `tf/`
- Requires Terraform `>= 1.0.8`, Docker, and AWS credentials

```sh
cd tf
terraform init
terraform plan
terraform apply
terraform destroy
```

- `terraform apply` builds the image, creates or updates ECR/ECS resources, and pushes the image
- State is local: `tf/terraform.tfstate`
- `aws_ecr_repository.this` uses `force_delete = true`, so `terraform destroy` can remove the repo even if images remain

## Build/runtime constraints

- Docker build uses buildx
- Image platform is `linux/amd64`
- ECS runtime is `X86_64`
- Keep those aligned or ECS will fail with `exec format error`

## Networking

- ECS service ingress on `var.container_port`
- ECS service egress to `0.0.0.0/0`
- Load balancer ingress on `var.load_balancer_port`
- Load balancer egress to `0.0.0.0/0`

## Environment and secrets

Environment:

- `NEXT_PUBLIC_WOODLAND_CREATURE`
- `API_KEY_SSM_PARAM_NAME`
- `AWS_REGION`
- `HOSTNAME=0.0.0.0`

Secrets:

- `STATIC_SECRET`
- API key in SSM at `/${formatted_project_name}/api_key`

## Health checks

```text
curl -I http://0.0.0.0:${container_port} || exit 1
```

`HOSTNAME=0.0.0.0` is set so the ECS health check works inside the container.
