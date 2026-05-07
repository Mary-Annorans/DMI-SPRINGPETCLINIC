provider "aws" {
  region  = var.region
  profile = var.aws_profile
}

data "aws_availability_zones" "available" {
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, 3)

  tags = {
    Project   = "spring-petclinic-microservices"
    ManagedBy = "terraform"
    Cluster   = var.cluster_name
  }
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.13"

  name = "${var.cluster_name}-vpc"
  cidr = "10.0.0.0/16"

  azs             = local.azs
  private_subnets = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  public_subnets  = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]

  enable_nat_gateway   = true
  single_nat_gateway   = true
  enable_dns_hostnames = true

  public_subnet_tags = {
    "kubernetes.io/role/elb" = 1
  }

  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = 1
  }

  tags = local.tags
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.24"

  cluster_name    = var.cluster_name
  cluster_version = var.kubernetes_version

  cluster_endpoint_public_access = true

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  enable_cluster_creator_admin_permissions = true

  eks_managed_node_groups = {
    default = {
      instance_types = [var.node_instance_type]
      capacity_type  = "ON_DEMAND"
      min_size       = var.node_min_count
      max_size       = var.node_max_count
      desired_size   = var.node_desired_count
    }
  }

  tags = local.tags
}

resource "null_resource" "verify_cluster" {
  depends_on = [module.eks]

  triggers = {
    cluster_name     = module.eks.cluster_name
    cluster_endpoint = module.eks.cluster_endpoint
  }

  provisioner "local-exec" {
    interpreter = ["PowerShell", "-Command"]
    command     = <<-EOT
      $ErrorActionPreference = 'Stop'

      Write-Host "[1/3] Checking EKS cluster status (visible in console)..."
      $status = aws eks describe-cluster --region ${var.region} --name ${module.eks.cluster_name} --profile ${var.aws_profile} --query 'cluster.status' --output text
      if ($status -ne 'ACTIVE') { throw "Cluster status is '$status', expected ACTIVE" }
      Write-Host "    Cluster ACTIVE."

      Write-Host "[2/3] Wiring kubectl..."
      aws eks update-kubeconfig --region ${var.region} --name ${module.eks.cluster_name} --profile ${var.aws_profile}
      if ($LASTEXITCODE -ne 0) { throw "aws eks update-kubeconfig failed (exit $LASTEXITCODE)" }

      Write-Host "[3/3] Verifying kubectl access — counting Ready nodes..."
      $json = kubectl get nodes -o json | ConvertFrom-Json
      $ready = @($json.items | Where-Object { ($_.status.conditions | Where-Object { $_.type -eq 'Ready' -and $_.status -eq 'True' }) }).Count
      if ($ready -lt ${var.node_min_count}) { throw "Only $ready node(s) Ready, expected >= ${var.node_min_count}" }
      Write-Host "    $ready node(s) Ready."

      Write-Host ""
      Write-Host "ACCEPTANCE OK: cluster ACTIVE, kubectl works, $ready nodes Ready."
    EOT
  }
}
