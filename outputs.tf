output "public_ip" {
  value       = oci_core_instance.homelab.public_ip
  description = "Public IPv4 address (no public SSH/HTTPS rules in security list)"
}

output "resolved_image_id" {
  value       = local.resolved_image_id
  description = "Ubuntu image OCID used to launch the instance"
}

output "tailscale_hint" {
  value       = "Connect over Tailscale SSH using your node's tailnet IP or MagicDNS hostname (user: ubuntu)"
  description = "Access guidance"
}
