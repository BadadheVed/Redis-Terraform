terraform {
  backend "s3" {
    bucket  = "velero-bucket-104"
    key     = "terraform/terraform.tfstate"
    region  = "ap-south-1"
    encrypt = true
    # DynamoDB state locking disabled - table schema mismatch
    # dynamodb_table = "terraform"
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}
