# fargate-nextjs-webapp

Next.js app deployed to ECS Fargate with Terraform. The Terraform in `tf/` also builds the container image, pushes it to ECR, and wires the pushed image into the ECS task definition.

## Local app

Run the app locally:

```sh
npm i
npm run build
npm run start
```

## Layout

- `/app` contains frontend code
- `/pages` contains server-side routes and page handlers
- `/tf` contains Terraform for AWS, Docker image build/push, and ECS infrastructure

## Terraform image flow

Terraform manages the full image path:

1. `aws_ecr_repository.this` creates the ECR repository
2. `docker_buildx_builder.app` creates a buildx builder
3. `docker_image.app` builds the image with buildx from the repo root
4. `docker_registry_image.app` pushes the built image to ECR
5. `aws_ecs_task_definition.task` uses `docker_registry_image.app.name` as the container image

The image is tagged as:

```text
<account>.dkr.ecr.<region>.amazonaws.com/fargate-nextjs-webapp:fargate-nextjs-webapp
```

## Build/runtime constraints

- The Docker build uses buildx via Terraform
- The image build is pinned to `linux/amd64`
- The ECS task runtime is pinned to `X86_64`

These need to stay aligned. If the image is built for `arm64` and ECS runs `X86_64`, the container will fail with `exec format error`.

## Networking

Security groups are defined as empty `aws_security_group` resources with separate `aws_security_group_rule` resources for ingress and egress.

Current rules:

- ECS service ingress on `var.container_port`
- ECS service egress to `0.0.0.0/0`
- Load balancer ingress on `var.load_balancer_port`
- Load balancer egress to `0.0.0.0/0`

## Environment and secrets

Runtime configuration in the task definition includes:

- `NEXT_PUBLIC_WOODLAND_CREATURE`
- `API_KEY_SSM_PARAM_NAME`
- `AWS_REGION`
- `HOSTNAME=0.0.0.0`

Secrets are stored in SSM Parameter Store:

- `STATIC_SECRET`
- API key parameter at `/${formatted_project_name}/api_key`

## Health checks

The container health check uses:

```text
curl -I http://0.0.0.0:${container_port} || exit 1
```

`HOSTNAME=0.0.0.0` is set in the task definition to keep ECS health checks working correctly inside the container.

## Notes

- The Docker provider authenticates to ECR with `aws_ecr_authorization_token`
- The ECS task image reference comes from the pushed registry image, not from a local-only Docker tag
- If you change image architecture settings, update both the Docker build platform and the ECS runtime platform together
