terraform {
  backend "s3" {
    bucket         = "goit-devops-tfstate-062534562399-us-east-2"
    key            = "lesson-5/terraform.tfstate"
    region         = "us-east-2"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
