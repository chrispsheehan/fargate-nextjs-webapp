provider "aws" {
  region = var.region
  default_tags {
    tags = {
      Project = "fargate-nextjs-webapp"
    }
  }
}

provider "docker" {
  registry_auth {
    address  = data.aws_ecr_authorization_token.this.proxy_endpoint
    username = data.aws_ecr_authorization_token.this.user_name
    password = data.aws_ecr_authorization_token.this.password
  }
}
