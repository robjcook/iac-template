terraform {
  # Read by both tools. A floor both OpenTofu 1.13 and Terraform 1.17 satisfy.
  required_version = ">= 1.12"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7" # >= 4.7, < 5.0
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.9"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.9"
    }
  }
}
