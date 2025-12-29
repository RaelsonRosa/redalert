# #!/usr/bin/env bash
# set -euo pipefail
# DIR=$(cd "$(dirname "$0")" && pwd)
# ROOT=$(cd "$DIR/.." && pwd)

# # Create kind cluster if not exists
# kind get clusters | grep -q exporter || kind create cluster --config "$DIR/kind-config.yaml" --name exporter

# kubectl create ns monitoring || true

# helm repo add prometheus-community https://prometheus-community.github.io/helm-charts || true
# helm repo add grafana https://grafana.github.io/helm-charts || true
# helm repo update

# # Install kube-prometheus-stack for Prometheus, Alertmanager and node-exporter
# helm upgrade --install prometheus prometheus-community/kube-prometheus-stack -n monitoring

# # Install Grafana
# helm upgrade --install grafana grafana/grafana -n monitoring --set persistence.enabled=false --set adminPassword='admin'

# # Wait until grafana is ready
# kubectl rollout status deploy/grafana -n monitoring --timeout=120s

# # Create configmap for dashboards
# kubectl create configmap grafana-dashboards --from-file=$ROOT/grafana/dashboards -n monitoring --dry-run=client -o yaml | kubectl apply -f -

# # Install oracle-exporter chart
# helm upgrade --install oracle-exporter $ROOT/charts/oracle-exporter -n monitoring --create-namespace

# echo "Deploy complete. Grafana admin:admin (if not changed). Access via port-forward:"
# echo "kubectl -n monitoring port-forward svc/grafana 3000:80"
