
resource "helm_release" "prometheus" {
  name       = "prometheus"
  chart      = "${path.module}/../../../charts/prometheus"
  namespace  = "monitoring"
  create_namespace = true
  wait       = true

  values = [file("${path.module}/../../../charts/prometheus/values.yaml")]
}

resource "helm_release" "grafana" {
  name       = "grafana"
  chart      = "${path.module}/../../../charts/grafana"
  namespace  = "monitoring"
  create_namespace = true

  values = [file("${path.module}/../../../charts/grafana/values.yaml")]
  
  depends_on = [helm_release.prometheus]
}

resource "helm_release" "alertmanager" {
  name       = "alertmanager"
  chart      = "${path.module}/../../../charts/alertmanager"
  namespace  = "monitoring"
  create_namespace = true

  values = [file("${path.module}/../../../charts/alertmanager/values.yaml")]
}

# resource "helm_release" "opencost" {
#   name       = "opencost"
#   chart      = "${path.module}/../../../charts/opencost"
#   namespace  = "finops"
#   create_namespace = true

#   values = [file("${path.module}/../../../charts/opencost/values.yaml")]
# }

resource "helm_release" "oracle_exporter" {
  name       = "oracle-exporter"
  chart      = "${path.module}/../../../charts/oracle-exporter"
  namespace  = "monitoring"
  create_namespace = true

  values = [file("${path.module}/../../../charts/oracle-exporter/values.yaml")]
}

resource "helm_release" "jmx_exporter" {
  name       = "jmx-exporter"
  chart      = "${path.module}/../../../charts/jmx-exporter"
  namespace  = "monitoring"
  create_namespace = true

  values = [file("${path.module}/../../../charts/jmx-exporter/values.yaml")]
}

resource "helm_release" "ingress_consolidado" {
  name       = "ingress-consolidado"
  chart      = "${path.module}/../../../charts/ingress"
  namespace  = "monitoring"
  create_namespace = true

  values = [file("${path.module}/../../../charts/ingress/values.yaml")]

  depends_on = [
    helm_release.grafana,
    helm_release.prometheus,
    helm_release.alertmanager,
    helm_release.oracle_exporter
  ]
}