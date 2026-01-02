terraform {
  required_providers {
    kind = {
      source  = "tehcyx/kind"
      version = "0.7.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "2.17.0"
    }
  }
}

locals {
  kind_raw_config = yamldecode(file("${path.module}/config/kind-config.yaml"))
}

resource "kind_cluster" "dev_cluster" {
  name           = "dev"
  wait_for_ready = true

  kind_config {
    kind        = local.kind_raw_config.kind
    api_version = local.kind_raw_config.apiVersion

    # Itera sobre os nós definidos no seu kind.config
    dynamic "node" {
      for_each = local.kind_raw_config.nodes
      content {
        role = node.value.role

        # Aplica o Patch de Ingress-Ready apenas se o nó for control-plane
        kubeadm_config_patches = node.value.role == "control-plane" ? [
          <<-EOF
          kind: InitConfiguration
          nodeRegistration:
            kubeletExtraArgs:
              node-labels: "ingress-ready=true"
          EOF
        ] : []

        # Mapeia as portas (80/443) do control-plane para o seu host
        dynamic "extra_port_mappings" {
          for_each = lookup(node.value, "extraPortMappings", [])
          content {
            container_port = extra_port_mappings.value.containerPort
            host_port      = extra_port_mappings.value.hostPort
            protocol       = "TCP"
          }
        }
      }
    }

    # Mantém as configurações de rede do seu arquivo
    networking {
      disable_default_cni = lookup(local.kind_raw_config.networking, "disableDefaultCNI", false)
      kube_proxy_mode     = lookup(local.kind_raw_config.networking, "kubeProxyMode", "iptables")
    }
  }
}

provider "helm" {
  kubernetes {
    host = kind_cluster.dev_cluster.endpoint
    client_certificate     = kind_cluster.dev_cluster.client_certificate
    client_key             = kind_cluster.dev_cluster.client_key
    cluster_ca_certificate = kind_cluster.dev_cluster.cluster_ca_certificate
  }
}

# Instalação do NGINX Ingress Controller otimizado para Kind
resource "helm_release" "ingress_nginx" {
  name       = "ingress-nginx"
  repository = "https://kubernetes.github.io/ingress-nginx"
  chart      = "ingress-nginx"
  namespace  = "ingress-nginx"
  create_namespace = true
  wait       = true # Aguarda o Ingress estar pronto antes de seguir
  timeout    = 600

  # Toleration para rodar no Control Plane
  set {
    name  = "controller.tolerations[0].key"
    value = "node-role.kubernetes.io/control-plane"
    type  = "string"
  }
  set {
    name  = "controller.tolerations[0].operator"
    value = "Exists"
    type  = "string"
  }
  set {
    name  = "controller.tolerations[0].effect"
    value = "NoSchedule"
    type  = "string"
  }

  # Estas configurações substituem as patches do arquivo deploy.yaml do Kind
  set {
    name  = "controller.hostPort.enabled"
    value = "true"
  }

  set {
    name  = "controller.terminationGracePeriodSeconds"
    value = "0"
  }

  set {
    name  = "controller.watchIngressWithoutClass"
    value = "true"
  }

  set {
    name  = "controller.nodeSelector.ingress-ready"
    value = "true"
    type  = "string"
  }

  set {
    name  = "controller.publishService.enabled"
    value = "false"
  }

  # Configura o tipo do serviço como NodePort (necessário para o Kind)
  set {
    name  = "controller.service.type"
    value = "NodePort"
  }

  depends_on = [kind_cluster.dev_cluster]
}


# EXECUÇÃO: Instala todos os módulos compartilhados
module "stack" {
  source     = "../modules/observability"
  depends_on = [helm_release.ingress_nginx] # Só instala após o ingress estar ON
}
