terraform {
  required_version = ">= 1.17.0"

  backend "oci" {
    bucket              = "oci-tfstate"
    key                 = "platform/terraform.tfstate"
    region              = "uk-london-1"
    config_file_profile = "DEFAULT"
  }

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 10.1"
    }
  }
}

provider "oci" {
  tenancy_ocid     = var.tenancy_ocid
  user_ocid        = var.user_ocid
  fingerprint      = var.fingerprint
  private_key_path = var.private_key_path
  region           = var.region
}
