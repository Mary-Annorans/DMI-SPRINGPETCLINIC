resource "random_password" "grafana_admin" {
  length  = 24
  special = false
}

locals {
  alertmanager_slack_enabled = var.alertmanager_slack_webhook_url != ""

  alertmanager_config = {
    global = {
      resolve_timeout = "5m"
    }
    route = {
      group_by        = ["namespace", "alertname"]
      group_wait      = "30s"
      group_interval  = "5m"
      repeat_interval = "12h"
      receiver        = local.alertmanager_slack_enabled ? "slack" : "null"
    }
    receivers = concat(
      [{ name = "null" }],
      local.alertmanager_slack_enabled ? [{
        name = "slack"
        slack_configs = [{
          api_url       = var.alertmanager_slack_webhook_url
          channel       = var.alertmanager_slack_channel
          send_resolved = true
          title         = "{{ .CommonAnnotations.summary }}"
          text          = "{{ range .Alerts }}{{ .Annotations.description }}\n{{ end }}"
        }]
      }] : []
    )
  }
}

resource "helm_release" "kube_prometheus_stack" {
  name             = "kube-prometheus-stack"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  version          = var.kube_prometheus_stack_version
  namespace        = "monitoring"
  create_namespace = true

  values = [yamlencode({
    grafana = {
      adminPassword = random_password.grafana_admin.result
      service = {
        type = "LoadBalancer"
        annotations = {
          "service.beta.kubernetes.io/aws-load-balancer-scheme" = "internet-facing"
          "service.beta.kubernetes.io/aws-load-balancer-type"   = "nlb"
        }
      }
      persistence = {
        enabled          = true
        type             = "pvc"
        storageClassName = "gp2"
        size             = "10Gi"
      }
    }
    prometheus = {
      prometheusSpec = {
        retention = "15d"
        storageSpec = {
          volumeClaimTemplate = {
            spec = {
              storageClassName = "gp2"
              accessModes      = ["ReadWriteOnce"]
              resources = {
                requests = {
                  storage = "20Gi"
                }
              }
            }
          }
        }
      }
    }
    alertmanager = {
      config = local.alertmanager_config
      alertmanagerSpec = {
        storage = {
          volumeClaimTemplate = {
            spec = {
              storageClassName = "gp2"
              accessModes      = ["ReadWriteOnce"]
              resources = {
                requests = {
                  storage = "5Gi"
                }
              }
            }
          }
        }
      }
    }
  })]

  depends_on = [module.eks]
}

resource "helm_release" "aws_for_fluent_bit" {
  name             = "aws-for-fluent-bit"
  repository       = "https://aws.github.io/eks-charts"
  chart            = "aws-for-fluent-bit"
  version          = var.fluent_bit_version
  namespace        = "amazon-cloudwatch"
  create_namespace = true

  values = [yamlencode({
    cloudWatch = {
      enabled = false
    }
    cloudWatchLogs = {
      enabled         = true
      region          = var.region
      logGroupName    = aws_cloudwatch_log_group.apps.name
      logStreamPrefix = "fluentbit-"
      autoCreateGroup = false
    }
    firehose      = { enabled = false }
    kinesis       = { enabled = false }
    elasticsearch = { enabled = false }
  })]

  depends_on = [
    module.eks,
    aws_cloudwatch_log_group.apps,
  ]
}
