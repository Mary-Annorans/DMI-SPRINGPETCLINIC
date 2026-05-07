# Spring Petclinic Microservices on AWS / EKS

This repository runs the Spring Petclinic microservices on EKS, provisioned with Terraform.

## Project layout

- `spring-petclinic-microservices/spring-petclinic-*` — 8 Java/Spring microservices.
- `spring-petclinic-microservices/terraform/bootstrap/` — S3 bucket + DynamoDB lock for remote state. Apply once; uses local state.
- `spring-petclinic-microservices/terraform/infra/` — VPC, EKS, ECR, RDS, kube-prometheus-stack, aws-for-fluent-bit, AWS Load Balancer Controller. Uses S3 backend.
- `spring-petclinic-microservices/terraform/eks/` — legacy directory; all resources destroyed. Do not modify.
- `spring-petclinic-microservices/k8s/base/` — Kustomize manifests for the 7 deployed microservices (admin-server has an ECR repo but no K8s manifest).
- `spring-petclinic-microservices/docker-compose.yml` — local dev stack; canonical source for service ports.

## Microservice ports

| Service              | Port |
|----------------------|------|
| api-gateway          | 8080 |
| customers-service    | 8081 |
| visits-service       | 8082 |
| vets-service         | 8083 |
| genai-service        | 8084 |
| discovery-server     | 8761 |
| config-server        | 8888 |
| admin-server         | 9090 |

## AWS context

- Profile: `mary-ann`
- Region: `eu-north-1`
- Cluster: `petclinic`
- State bucket: `petclinic-tfstate-mary-ann-eu-north-1`
- Lock table: `petclinic-tflock`

## Workflow

```
# One-time: state backend
cd spring-petclinic-microservices/terraform/bootstrap
terraform init && terraform apply -auto-approve

# Main infra
cd ../infra
terraform init && terraform apply

# Wire kubectl
aws eks update-kubeconfig --region eu-north-1 --name petclinic --profile mary-ann

# Edit k8s/base/kustomization.yaml: replace ACCOUNT_ID with your AWS account number
kubectl apply -k spring-petclinic-microservices/k8s/base
```

## Conventions

- Don't run `terraform apply` or `terraform destroy` without explicit user confirmation; both touch real AWS resources and bill.
- Don't push commits without an explicit ask.
- ECR repo naming: `petclinic/<service>` (matches K8s manifest image references).
- Helm chart versions are pinned in `terraform/infra/variables.tf` — bump deliberately.
- The `genai-service` requires `OPENAI_API_KEY` (or Azure OpenAI vars) — set via Kubernetes Secret before deploy.
- DB credentials in `k8s/base/db-secret.yaml` are a stub — real password lives in Secrets Manager (`db_master_secret_arn` output) and must be synced before customers/visits/vets services start.
