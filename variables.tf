variable "tenancy_ocid" {
  type        = string
  description = "OCI Tenancy OCID (also the root compartment OCID)"
}

variable "compartment_ocid" {
  type        = string
  description = "Target compartment OCID for VCN and compute resources"
}

variable "user_ocid" {
  type        = string
  description = "OCI User OCID"
}

variable "fingerprint" {
  type        = string
  description = "OCI API signing key fingerprint"
}

variable "private_key_path" {
  type        = string
  description = "Path to OCI API private key PEM"
  default     = "~/.oci/oci_api_key.pem"
}

variable "region" {
  type        = string
  description = "OCI region"
  default     = "uk-london-1"
}

variable "availability_domain_index" {
  type        = number
  description = "Index into data.oci_identity_availability_domains (0, 1, or 2 in uk-london-1)"
  default     = 0
}

variable "ssh_public_key_path" {
  type        = string
  description = "Path to SSH public key for emergency/initial authorized_keys"
  default     = "~/.ssh/id_ed25519.pub"
}

variable "name_prefix" {
  type        = string
  description = "Prefix for OCI network resource display names"
  default     = "homelab"
}

variable "vm_display_name" {
  type        = string
  description = "Display name for the general-purpose OCI VM"
  default     = "homelab-vm"
}

variable "micro_vm_display_name" {
  type        = string
  description = "Display name for the E2 micro VM"
  default     = "homelab-micro"
}

variable "ocpus" {
  type        = number
  description = "Ampere A1 OCPUs"
  default     = 1
}

variable "memory_in_gbs" {
  type        = number
  description = "Ampere A1 RAM in GB"
  default     = 6
}

variable "boot_volume_size_in_gbs" {
  type        = number
  description = "Homelab VM boot volume size in GB"
  default     = 50
}

variable "ubuntu_operating_system_version" {
  type        = string
  description = "Ubuntu LTS version filter when ubuntu_image_ocid is empty"
  default     = "26.04"
}

variable "ubuntu_image_ocid" {
  type        = string
  description = "Optional pinned Ubuntu image OCID to prevent drift"
  default     = ""
}

variable "micro_ubuntu_image_ocid" {
  type        = string
  description = "Optional pinned x86-64 Ubuntu image OCID for the E2 micro VM"
  default     = ""
}

variable "tailscale_auth_key" {
  type        = string
  description = "Tailscale auth key for unattended enrollment"
  sensitive   = true
}

variable "tailscale_accept_dns" {
  type        = bool
  description = "Whether Tailscale should accept MagicDNS/global DNS on the VM"
  default     = true
}
