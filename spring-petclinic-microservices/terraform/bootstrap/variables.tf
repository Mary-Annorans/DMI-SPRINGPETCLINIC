variable "aws_profile" {
  type    = string
  default = "mary-ann"
}

variable "region" {
  type    = string
  default = "eu-north-1"
}

variable "project" {
  type    = string
  default = "spring-petclinic-microservices"
}

variable "state_bucket_name" {
  description = "Globally-unique S3 bucket for Terraform remote state"
  type        = string
  default     = "petclinic-tfstate-mary-ann-eu-north-1"
}

variable "lock_table_name" {
  description = "DynamoDB table name for Terraform state locking"
  type        = string
  default     = "petclinic-tflock"
}
