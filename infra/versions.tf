terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # State bucket was created by hand (managed-by=hand): Terraform needs it before it can start.
  # Region is not set here: pass it at init with -backend-config="region=$AWS_DEFAULT_REGION".
  backend "s3" {
    bucket       = "novapay-tfstate-XYZ"
    key          = "infra/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}

# Region comes from AWS_DEFAULT_REGION (us-east-1).
provider "aws" {
  default_tags {
    tags = {
      project = "novapay"
    }
  }
}
