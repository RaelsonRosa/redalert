module "infra" {
  source         = "../../modules/infrastructure/oci"
  compartment_id = var.compartment_id
}

module "observability" {
  source     = "../../modules/observability/k8s-stack"
  depends_on = [module.infra]
}
