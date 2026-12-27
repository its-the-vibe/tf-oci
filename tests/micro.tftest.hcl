mock_provider "oci" {
  mock_data "oci_identity_availability_domains" {
    defaults = {
      availability_domains = [{
        compartment_id = "test-compartment"
        id             = "test-ad-id"
        name           = "test-ad"
      }]
    }
  }
}

variables {
  tenancy_ocid            = "test-tenancy"
  compartment_ocid        = "test-compartment"
  user_ocid               = "test-user"
  fingerprint             = "test-fingerprint"
  ssh_public_key_path     = "terraform.tfvars.example"
  tailscale_auth_key      = "shared-key"
  ubuntu_image_ocid       = "arm-image"
  micro_ubuntu_image_ocid = "x86-image"
  micro_vm_display_name   = "custom-micro"
  boot_volume_size_in_gbs = 80
}

run "micro_instance_configuration" {
  command = apply

  assert {
    condition     = oci_core_instance.micro.shape == "VM.Standard.E2.1.Micro" && data.oci_core_images.ubuntu_x86_64.shape == "VM.Standard.E2.1.Micro" && oci_core_instance.micro.source_details[0].source_id == "x86-image" && oci_core_instance.homelab.source_details[0].source_id == "arm-image"
    error_message = "The micro VM must use the E2 shape and its own x86 image, without changing the homelab image."
  }

  assert {
    condition     = oci_core_instance.micro.display_name == "custom-micro" && oci_core_instance.micro.create_vnic_details[0].display_name == "custom-micro-vnic"
    error_message = "The micro VM and its VNIC must use the configured display name."
  }

  assert {
    condition     = oci_core_instance.micro.source_details[0].boot_volume_size_in_gbs == "50" && oci_core_instance.homelab.source_details[0].boot_volume_size_in_gbs == "80"
    error_message = "The micro boot volume must remain 50 GB independently of the homelab boot volume setting."
  }

  assert {
    condition     = nonsensitive(strcontains(base64decode(oci_core_instance.micro.metadata["user_data"]), "tailscale up --auth-key=\"shared-key\"") && strcontains(base64decode(oci_core_instance.homelab.metadata["user_data"]), "tailscale up --auth-key=\"shared-key\""))
    error_message = "Both VMs must enroll using the shared Tailscale auth key."
  }

  assert {
    condition     = length(oci_core_instance.micro.create_vnic_details[0].nsg_ids) == 0 && length(oci_core_instance.homelab.create_vnic_details[0].nsg_ids) == 0 && alltrue([for rule in oci_core_security_list.tailscale_only.ingress_security_rules : rule.protocol != "6"])
    error_message = "Neither VM should use a bastion security group or expose public TCP ingress."
  }
}

run "image_lookup_uses_each_shape" {
  command = plan

  variables {
    ubuntu_image_ocid       = ""
    micro_ubuntu_image_ocid = ""
  }

  override_data {
    target = data.oci_core_images.ubuntu_aarch64
    values = { images = [{ id = "discovered-arm-image" }] }
  }

  override_data {
    target = data.oci_core_images.ubuntu_x86_64
    values = { images = [{ id = "discovered-x86-image" }] }
  }

  assert {
    condition     = local.resolved_image_id == "discovered-arm-image" && local.micro_resolved_image_id == "discovered-x86-image"
    error_message = "The homelab and micro VM must resolve images from their respective shape-specific lookups."
  }
}
