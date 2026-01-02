#!/bin/bash

# --- SCRIPT DE SETUP: PROJETO OBSERVABILIDADE FINOPS ---
# Este script instala o OpenTofu e sobe o cluster local (Kind) com a stack de observabilidade.

set -e # Aborta o script se qualquer comando falhar

echo "-----------------------------------------------------"
echo "🛠️ 3. Iniciando Deploy Local (iac/local)..."
echo "-----------------------------------------------------"

# Entra na pasta do ambiente local
cd iac/local

# Inicializa o OpenTofu (instala provedores Kind e Helm)
tofu init

# Planeja e aplica a infraestrutura e os Helm Charts
tofu apply -auto-approve

echo "-----------------------------------------------------"
echo "🏁 SETUP CONCLUÍDO!"
echo "-----------------------------------------------------"
echo "📊 Grafana: http://grafana.local"
echo "📈 Prometheus: http://prometheus.local"
echo "⚠️  Alertmanager: http://alertmanager.local"
echo "-----------------------------------------------------"
