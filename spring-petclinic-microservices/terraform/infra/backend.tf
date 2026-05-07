terraform {
  backend "s3" {
    bucket         = "petclinic-tfstate-mary-ann-eu-north-1"
    key            = "infra/terraform.tfstate"
    region         = "eu-north-1"
    dynamodb_table = "petclinic-tflock"
    encrypt        = true
    profile        = "mary-ann"
  }
}
