output "state_bucket_name" {
  value = aws_s3_bucket.tfstate.id
}

output "lock_table_name" {
  value = aws_dynamodb_table.tflock.name
}

output "backend_block" {
  description = "Drop this into terraform/infra/backend.tf, then run `terraform init -migrate-state` from terraform/infra"
  value       = <<-EOT
    terraform {
      backend "s3" {
        bucket         = "${aws_s3_bucket.tfstate.id}"
        key            = "infra/terraform.tfstate"
        region         = "${var.region}"
        dynamodb_table = "${aws_dynamodb_table.tflock.name}"
        encrypt        = true
        profile        = "${var.aws_profile}"
      }
    }
  EOT
}
