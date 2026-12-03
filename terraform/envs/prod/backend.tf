terraform {
  backend "s3" {
    # Bootstrap a versioned S3 state bucket first, then replace this placeholder before initializing.
    bucket       = "REPLACE_WITH_VERSIONED_TERRAFORM_STATE_BUCKET"
    key          = "himali/prod/terraform.tfstate"
    region       = "ap-south-1"
    use_lockfile = true
    encrypt      = true
  }
}
