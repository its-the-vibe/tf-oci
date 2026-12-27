terraform {
  required_version = ">= 1.12.0"

  # Update bucket and namespace before running `terraform init`.
  backend "oci" {
    bucket              = "oci-tfstate"
    namespace           = "REPLACE_WITH_NAMESPACE"
    key                 = "platform/terraform.tfstate"
    region              = "uk-london-1"
    config_file_profile = "DEFAULT"
  }

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 7.0"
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
