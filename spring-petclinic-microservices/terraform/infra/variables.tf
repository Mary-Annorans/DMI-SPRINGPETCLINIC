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

variable "cluster_name" {
  type    = string
  default = "petclinic"
}

variable "kubernetes_version" {
  type    = string
  default = "1.31"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "private_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
}

variable "node_instance_type" {
  type    = string
  default = "t3.medium"
}

variable "node_desired_count" {
  type    = number
  default = 3
}

variable "node_min_count" {
  type    = number
  default = 2
}

variable "node_max_count" {
  type    = number
  default = 4
}

variable "microservices" {
  type = list(string)
  default = [
    "admin-server",
    "api-gateway",
    "config-server",
    "customers-service",
    "discovery-server",
    "genai-service",
    "vets-service",
    "visits-service",
  ]
}

variable "ecr_image_retention_count" {
  type    = number
  default = 10
}

variable "db_engine_version" {
  type    = string
  default = "8.0"
}

variable "db_instance_class" {
  type    = string
  default = "db.t3.micro"
}

variable "db_allocated_storage" {
  type    = number
  default = 20
}

variable "db_max_allocated_storage" {
  type    = number
  default = 50
}

variable "db_name" {
  type    = string
  default = "petclinic"
}

variable "db_username" {
  type    = string
  default = "petclinic_admin"
}

variable "log_retention_days" {
  type    = number
  default = 14
}

variable "kube_prometheus_stack_version" {
  description = "Helm chart version for prometheus-community/kube-prometheus-stack"
  type        = string
  default     = "65.5.0"
}

variable "fluent_bit_version" {
  description = "Helm chart version for aws/aws-for-fluent-bit"
  type        = string
  default     = "0.1.34"
}

variable "lb_controller_version" {
  description = "Helm chart version for aws-load-balancer-controller"
  type        = string
  default     = "1.8.2"
}

variable "alertmanager_slack_webhook_url" {
  description = "Slack incoming-webhook URL for Alertmanager. Leave empty to disable Slack alerts."
  type        = string
  default     = ""
  sensitive   = true
}

variable "alertmanager_slack_channel" {
  description = "Slack channel (with #) for Alertmanager messages"
  type        = string
  default     = "#alerts"
}
