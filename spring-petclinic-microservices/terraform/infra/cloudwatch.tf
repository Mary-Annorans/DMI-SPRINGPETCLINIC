resource "aws_cloudwatch_log_group" "apps" {
  name              = "/aws/eks/${var.cluster_name}/apps"
  retention_in_days = var.log_retention_days
  tags              = local.tags
}

resource "aws_cloudwatch_log_group" "dataplane" {
  name              = "/aws/eks/${var.cluster_name}/dataplane"
  retention_in_days = var.log_retention_days
  tags              = local.tags
}

resource "aws_cloudwatch_log_group" "host" {
  name              = "/aws/eks/${var.cluster_name}/host"
  retention_in_days = var.log_retention_days
  tags              = local.tags
}
