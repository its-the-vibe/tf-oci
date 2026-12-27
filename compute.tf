data "oci_core_images" "ubuntu_aarch64" {
  compartment_id           = var.compartment_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = var.ubuntu_operating_system_version
  shape                    = "VM.Standard.A1.Flex"
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

data "oci_core_images" "ubuntu_x86_64" {
  compartment_id           = var.compartment_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = var.ubuntu_operating_system_version
  shape                    = "VM.Standard.E2.1.Micro"
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

locals {
  resolved_image_id       = var.ubuntu_image_ocid != "" ? var.ubuntu_image_ocid : data.oci_core_images.ubuntu_aarch64.images[0].id
  micro_resolved_image_id = var.micro_ubuntu_image_ocid != "" ? var.micro_ubuntu_image_ocid : data.oci_core_images.ubuntu_x86_64.images[0].id
  accept_dns_flag         = var.tailscale_accept_dns ? "--accept-dns=true" : "--accept-dns=false"
}

resource "oci_core_instance" "homelab" {
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[var.availability_domain_index].name
  compartment_id      = var.compartment_ocid
  display_name        = var.vm_display_name
  shape               = "VM.Standard.A1.Flex"

  shape_config {
    ocpus         = var.ocpus
    memory_in_gbs = var.memory_in_gbs
  }

  create_vnic_details {
    subnet_id        = oci_core_subnet.public.id
    assign_public_ip = true
    display_name     = "${var.vm_display_name}"
  }

  source_details {
    source_type             = "image"
    source_id               = local.resolved_image_id
    boot_volume_size_in_gbs = var.boot_volume_size_in_gbs
  }

  metadata = {
    ssh_authorized_keys = file(var.ssh_public_key_path)
    user_data = base64encode(<<-EOF
      #cloud-config
      package_update: true
      packages:
        - ca-certificates
        - curl
        - git
        - jq
        - unzip
      runcmd:
        - mkdir -p /opt/workloads
        - curl -fsSL https://tailscale.com/install.sh | sh
        - tailscale up --auth-key="${var.tailscale_auth_key}" --ssh ${local.accept_dns_flag}
    EOF
    )
  }

  lifecycle {
    ignore_changes = [source_details[0].source_id, metadata["user_data"]]
  }
}

resource "oci_core_instance" "micro" {
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[var.availability_domain_index].name
  compartment_id      = var.compartment_ocid
  display_name        = var.micro_vm_display_name
  shape               = "VM.Standard.E2.1.Micro"

  create_vnic_details {
    subnet_id        = oci_core_subnet.public.id
    assign_public_ip = true
    display_name     = "${var.micro_vm_display_name}"
  }

  source_details {
    source_type             = "image"
    source_id               = local.micro_resolved_image_id
    boot_volume_size_in_gbs = 50
  }

  metadata = {
    ssh_authorized_keys = file(var.ssh_public_key_path)
    user_data = base64encode(<<-EOF
      #cloud-config
      package_update: true
      packages:
        - ca-certificates
        - curl
        - git
        - jq
        - unzip
      runcmd:
        - curl -fsSL https://tailscale.com/install.sh | sh
        - tailscale up --auth-key="${var.tailscale_auth_key}" --ssh ${local.accept_dns_flag}
    EOF
    )
  }

  lifecycle {
    ignore_changes = [source_details[0].source_id, metadata["user_data"]]
  }
}
