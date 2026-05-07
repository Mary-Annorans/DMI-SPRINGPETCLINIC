# Project memory

Working notes for petclinic-on-EKS. Update as state changes.

## Provisioned resources (after `terraform apply` in `terraform/infra/`)

- VPC `petclinic-vpc`, 3 public + 3 private subnets across 3 AZs in eu-north-1
- EKS cluster `petclinic` (k8s 1.31), managed node group (t3.medium, autoscaling 2–4)
- 8 ECR repos: `petclinic/{admin-server,api-gateway,config-server,customers-service,discovery-server,genai-service,vets-service,visits-service}`
- RDS MySQL 8 (`petclinic-mysql`, db.t3.micro), master password in Secrets Manager
- Cluster addons: coredns, kube-proxy, vpc-cni, eks-pod-identity-agent, aws-ebs-csi-driver
- Helm releases: kube-prometheus-stack (monitoring ns), aws-for-fluent-bit (amazon-cloudwatch ns), aws-load-balancer-controller (kube-system ns)
- CloudWatch log groups: `/aws/eks/petclinic/{apps,dataplane,host}`
- Remote state: S3 `petclinic-tfstate-mary-ann-eu-north-1`, DynamoDB lock `petclinic-tflock`

## Useful commands

```
# Grafana password
terraform -chdir=spring-petclinic-microservices/terraform/infra output -raw grafana_admin_password

# Grafana URL (NLB)
kubectl -n monitoring get svc kube-prometheus-stack-grafana -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'

# api-gateway ALB hostname
kubectl -n petclinic get ingress api-gateway -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'

# Tail app logs
aws logs tail /aws/eks/petclinic/apps --follow --region eu-north-1 --profile mary-ann

# RDS endpoint
terraform -chdir=spring-petclinic-microservices/terraform/infra output db_endpoint

# Read RDS master password from Secrets Manager
aws secretsmanager get-secret-value --secret-id $(terraform -chdir=spring-petclinic-microservices/terraform/infra output -raw db_master_secret_arn) --region eu-north-1 --profile mary-ann --query SecretString --output text
```

## Known gaps / TODO

- Zipkin tracing not deployed (compose has it; cluster doesn't). Add later if needed.
- DB Secret in `k8s/base/db-secret.yaml` is a stub — real DB password lives in Secrets Manager and must be synced (e.g. External Secrets Operator) before customers/visits/vets services start.
- Alertmanager Slack webhook is empty unless `alertmanager_slack_webhook_url` is set in `terraform.tfvars`.
- admin-server has an ECR repo but no K8s manifest yet (was excluded from the deployed-services list).
- Image tags in `k8s/base/kustomization.yaml` use `latest` and a literal `ACCOUNT_ID` placeholder — replace with your AWS account ID before `kubectl apply`.
