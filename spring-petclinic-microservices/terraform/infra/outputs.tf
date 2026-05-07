output "cluster_name" {
  value = module.eks.cluster_name
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "cluster_region" {
  value = var.region
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "private_subnet_ids" {
  value = module.vpc.private_subnets
}

output "public_subnet_ids" {
  value = module.vpc.public_subnets
}

output "ecr_repository_urls" {
  description = "Map of microservice name -> ECR repo URL"
  value       = { for name, repo in aws_ecr_repository.this : name => repo.repository_url }
}

output "configure_kubectl" {
  description = "Run this to point kubectl at the new cluster"
  value       = "aws eks update-kubeconfig --region ${var.region} --name ${module.eks.cluster_name} --profile ${var.aws_profile}"
}

output "ecr_login_command" {
  description = "Run this to authenticate Docker against ECR"
  value       = "aws ecr get-login-password --region ${var.region} --profile ${var.aws_profile} | docker login --username AWS --password-stdin ${local.account_id}.dkr.ecr.${var.region}.amazonaws.com"
}

output "db_endpoint" {
  description = "RDS MySQL endpoint host:port"
  value       = aws_db_instance.petclinic.endpoint
}

output "db_address" {
  description = "RDS MySQL hostname only"
  value       = aws_db_instance.petclinic.address
}

output "db_name" {
  value = aws_db_instance.petclinic.db_name
}

output "db_username" {
  value = aws_db_instance.petclinic.username
}

output "db_master_secret_arn" {
  description = "Secrets Manager ARN holding the RDS master password (rotated by RDS)"
  value       = aws_db_instance.petclinic.master_user_secret[0].secret_arn
}

output "grafana_admin_password" {
  description = "Grafana admin password. Read with: terraform output -raw grafana_admin_password"
  value       = random_password.grafana_admin.result
  sensitive   = true
}

output "grafana_service_hint" {
  description = "After apply, find the Grafana NLB hostname with this command"
  value       = "kubectl -n monitoring get svc kube-prometheus-stack-grafana -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'"
}

output "cloudwatch_app_log_group" {
  value = aws_cloudwatch_log_group.apps.name
}
