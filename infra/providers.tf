# The AWS provider and the S3 backend use the AWS CLI credential chain.
# Configure IAM user credentials outside this repository.
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
      Owner       = "bongoDev"
    }
  }
}
