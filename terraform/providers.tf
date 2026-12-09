terraform {
  required_version = ">=1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~>6.0"
    }
  }
}
provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      ManagedBy   = "Terraform"
      ProjectName = var.project_name
      Environment = "Lab"
    }
  }
}

data "aws-caller-identity" "current" {}
