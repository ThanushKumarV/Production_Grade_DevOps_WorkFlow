terraform {
  backend "s3" {
    bucket         = "my-terraform-state-bucket-7842"
    key            = "envs/dev/terraform.tfstate"
    region         = "us-east-1"

    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
