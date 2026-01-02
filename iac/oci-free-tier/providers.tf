# Configura o provedor da Oracle
provider "oci" {
  tenancy_ocid     = var.tenancy_ocid
  user_ocid        = var.user_ocid
  private_key_path = var.private_key_path
  fingerprint      = var.fingerprint
  region           = var.region
}

# Configura o provedor de Helm para instalar pacotes no K8s
provider "helm" {
  kubernetes {
    # Pega o certificado e o endereço do cluster criado no módulo 'infra'
    host                   = module.infra.cluster_endpoint
    cluster_ca_certificate = base64decode(module.infra.cluster_ca)
    # ... autenticação via token
  }
}
