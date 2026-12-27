output "public_ip" {
  value       = oci_core_instance.homelab.public_ip
  description = "Public IPv4 address (no public SSH/HTTPS rules in security list)"
}

output "resolved_image_id" {
  value       = local.resolved_image_id
  description = "Ubuntu image OCID used to launch the instance"
}

output "micro_public_ip" {
  value       = oci_core_instance.micro.public_ip
  description = "E2 micro public IPv4 address (no public SSH/HTTPS rules in security list)"
}

output "micro_resolved_image_id" {
  value       = local.micro_resolved_image_id
  description = "x86-64 Ubuntu image OCID used to launch the E2 micro VM"
}

output "tailscale_hint" {
  value       = "Connect over Tailscale SSH using your node's tailnet IP or MagicDNS hostname (user: ubuntu)"
  description = "Access guidance"
}
