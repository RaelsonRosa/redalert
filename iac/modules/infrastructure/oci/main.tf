resource "oci_core_vcn" "observability_vcn" {
  cidr_block     = "10.0.0.0/16"
  compartment_id = var.compartment_id
  display_name   = "observability-vcn"
}

resource "oci_containerengine_cluster" "oke_cluster" {
  compartment_id     = var.compartment_id
  endpoint_config { is_public_ip_enabled = true }
  kubernetes_version = "v1.31.1" 
  name               = "finops-cluster"
  vcn_id             = oci_core_vcn.observability_vcn.id
}

# Node Pool configurado para o Free Tier (ARM)
resource "oci_containerengine_node_pool" "arm_pool" {
  cluster_id         = oci_containerengine_cluster.oke_cluster.id
  compartment_id     = var.compartment_id
  node_shape         = "VM.Standard.A1.Flex"
  node_shape_config {
    ocpus  = 4
    memory_in_gbs = 24
  }
  # ... subnets e configs de rede
}
