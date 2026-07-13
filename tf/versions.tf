terraform {
  required_version = ">= 1.0.8"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "= 6.40.0"
    }
    docker = {
      source  = "kreuzwerker/docker"
      version = "= 4.4.0"
    }
  }
}