# The state bucket must exist before initialization.
# Pass the bucket name using -backend-config="bucket=YOUR_BUCKET".
terraform {
  backend "s3" {
    key          = "dev/infra/terraform.tfstate"
    region       = "us-west-2"
    encrypt      = true
    use_lockfile = true
  }
}
