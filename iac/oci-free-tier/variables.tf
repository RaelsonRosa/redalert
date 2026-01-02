variable "tenancy_ocid" {
  type        = string
  description = "OCID da Tenancy (conta principal)"
  sensitive   = true
}

variable "user_ocid" {
  type        = string
  description = "OCID do usuário que fará o deploy"
  sensitive   = true
}

variable "fingerprint" {
  type        = string
  description = "Fingerprint da chave API gerada no console OCI"
}

variable "private_key_path" {
  type        = string
  description = "Caminho local para a chave privada (.pem)"
}

variable "region" {
  type        = string
  description = "Região da OCI (ex: us-ashburn-1, sa-saopaulo-1)"
  default     = "us-ashburn-1"
}

variable "compartment_id" {
  type        = string
  description = "OCID do Compartment onde os recursos serão criados"
  sensitive   = true
}
