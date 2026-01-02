#!/bin/bash

# --- SCRIPT DE SETUP: PROJETO OBSERVABILIDADE FINOPS ---
# Este script instala o OpenTofu e sobe o cluster local (Kind) com a stack de observabilidade.

set -e # Aborta o script se qualquer comando falhar

echo "-----------------------------------------------------"
echo "🚀 1. Instalando OpenTofu (Ubuntu)..."
echo "-----------------------------------------------------"

if ! command -v tofu &> /dev/null; then
    sudo apt update && sudo apt install -y curl gnupg apt-transport-https ca-certificates
    sudo install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://get.opentofu.org/opentofu.gpg | sudo tee /etc/apt/keyrings/opentofu.gpg >/dev/null
    curl -fsSL https://packages.opentofu.org/opentofu/tofu/gpgkey | sudo gpg --no-tty --batch --dearmor -o /etc/apt/keyrings/opentofu-repo.gpg >/dev/null
    echo "deb [signed-by=/etc/apt/keyrings/opentofu.gpg,/etc/apt/keyrings/opentofu-repo.gpg] https://packages.opentofu.org/opentofu/tofu/any/ any main" | sudo tee /etc/apt/sources.list.d/opentofu.list > /dev/null
    sudo apt update && sudo apt install -y tofu
    echo "✅ OpenTofu instalado com sucesso!"
else
    echo "ℹ️ OpenTofu já está instalado."
fi

echo "-----------------------------------------------------"
echo "🌐 2. Configurando rede local (necessário sudo)..."
echo "-----------------------------------------------------"

HOSTS_LINE="127.0.0.1 grafana.local prometheus.local alertmanager.local oracle-exporter.local"
if ! grep -q "grafana.local" /etc/hosts; then
    echo "$HOSTS_LINE" | sudo tee -a /etc/hosts
    echo "✅ Hosts adicionados ao /etc/hosts."
else
    echo "ℹ️ Hosts já configurados."
fi
