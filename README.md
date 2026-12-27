# OCI Homelab Starter (Terraform + Tailscale + Ubuntu 26.04 LTS)

A general-purpose starter Terraform configuration for **Oracle Cloud Infrastructure (`uk-london-1`)** designed for:
- **Terraform 1.12+** with the native `oci` Object Storage backend (portable to OpenTofu later)
- **Tailscale-first networking** (no public SSH or HTTPS ports; UDP `41641` for direct WireGuard peers)
- **General-purpose Ampere A1** (`VM.Standard.A1.Flex`, `linux/arm64`) running **Ubuntu 26.04 LTS**
- **Additional Tailscale-accessible VM** (`VM.Standard.E2.1.Micro`, `linux/amd64`)
- **Thin `cloud-init` bootstrap** (Tailscale enrollment + base OS tools; K3s/Docker/GHCR workloads managed separately)

## Project Structure

```text
oci-homelab-starter/
├── versions.tf
├── variables.tf
├── network.tf
├── compute.tf
├── outputs.tf
├── backend.hcl.example
├── terraform.tfvars.example
└── scripts/
    └── create-state-bucket.sh
```

## Prerequisites

1. **OCI API signing key & `~/.oci/config`** with a `[DEFAULT]` profile for `uk-london-1`.
2. **SSH keypair** (e.g., `~/.ssh/id_ed25519` and `~/.ssh/id_ed25519.pub`).
3. **OCI CLI** (`brew install oci-cli`) for creating the initial state bucket and checking image OCIDs.
4. **Reusable Tailscale auth key** for enrolling both VMs (generate in the Tailscale Admin Console, then rotate or revoke it after provisioning).

## Step 1: Create the Initial State Bucket (Out-of-Band)

Terraform's `oci` backend requires the Object Storage bucket to exist before `terraform init`.

### Option A: Helper script (OCI CLI)

```bash
chmod +x scripts/create-state-bucket.sh
./scripts/create-state-bucket.sh oci-tfstate
```

### Option B: Manual OCI CLI

```bash
NAMESPACE=$(oci os ns get --query 'data' --raw-output)
TENANCY_OCID=$(awk -F= '/^tenancy=/{gsub(/^[ 	]+|[ 	]+$/, "", $2); print $2}' ~/.oci/config)

echo "Namespace: $NAMESPACE"
echo "Tenancy/Root Compartment OCID: $TENANCY_OCID"

oci os bucket create \
  --compartment-id "$TENANCY_OCID" \
  --name oci-tfstate \
  --namespace-name "$NAMESPACE" \
  --versioning Enabled
```

### Option C: OCI Console

1. Confirm your region is **uk-london-1**.
2. Go to **Storage → Object Storage → Buckets → Create Bucket**.
3. Name it `oci-tfstate` (generic, shared across stacks), keep visibility **Private**, tier **Standard**, and enable **Object Versioning**.
4. Note your **Namespace** from **Profile → Tenancy**.

## Step 2: Configure Variables & Backend

1. Copy the example variables file:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Fill in `tenancy_ocid`, `compartment_ocid`, `user_ocid`, `fingerprint`, `ssh_public_key_path`, and `tailscale_auth_key`.
   Set `name_prefix` to customize OCI network resource display names; `vm_display_name` and `micro_vm_display_name` configure the VM display names separately.
3. Create a local backend config from the example and set your OCI namespace:
   ```bash
   cp backend.hcl.example backend.local.hcl
   ```
   Replace `REPLACE_WITH_NAMESPACE` in `backend.local.hcl`. This file is ignored by Git.
4. Check whether **Ubuntu 26.04 LTS** (`VM.Standard.A1.Flex`, `uk-london-1`) is published in your tenancy catalog:
   ```bash
   TENANCY_OCID=$(awk -F= '/^tenancy=/{gsub(/^[ 	]+|[ 	]+$/, "", $2); print $2}' ~/.oci/config)
   oci compute image list --all \
     --compartment-id "$TENANCY_OCID" \
     --region uk-london-1 \
     --operating-system "Canonical Ubuntu" \
     --operating-system-version "26.04" \
     --shape "VM.Standard.A1.Flex" \
     --query 'data[].{name:"display-name", version:"operating-system-version", created:"time-created", id:id}' \
     --output table
   ```
   - If a 26.04 image is returned, you can optionally set `ubuntu_image_ocid` in `terraform.tfvars` to pin it and avoid drift.
   - If no 26.04 image is listed yet in `uk-london-1`, set `ubuntu_operating_system_version = "24.04"` in `terraform.tfvars` (or pin a 24.04 image OCID).
   - Repeat the image query with `--shape "VM.Standard.E2.1.Micro"` for the x86-64 VM. Both instances use `ubuntu_operating_system_version`; optionally pin the micro image separately with `micro_ubuntu_image_ocid`. The shape and image must be available in the selected availability domain.

## Step 3: Initialize, Plan, and Apply

```bash
terraform init -backend-config=backend.local.hcl
terraform plan
terraform apply
```

## Step 4: Verify

- Check `terraform output` for `public_ip` and `tailscale_hint`.
- From another device on your tailnet:
  ```bash
  tailscale status
  ssh ubuntu@<tailscale-ip-or-magicdns>
  ```
- On the VM, verify `cloud-init` finished and Tailscale is connected:
  ```bash
  cloud-init status --wait
  tailscale ip -4
  ```
- Connect to either VM directly over Tailscale using its tailnet IP or MagicDNS hostname. Your tailnet policy must allow the connection.

## Notes & Hygiene

- **No public SSH/HTTPS:** Public `22` and `443` are omitted in `network.tf`. Keep OCI Cloud Shell / Console Connection handy for recovery.
- **State hygiene:** The Tailscale auth key passed via `user_data` is stored in Terraform state; rotate or revoke it after both VMs enroll.
- **Capacity and cost:** Availability of E2 micro capacity is not guaranteed. Its CPU and memory are fixed by the shape, and its boot volume is 50 GB, independent of the homelab VM's `boot_volume_size_in_gbs`. Check OCI Always Free limits and pricing for your tenancy before applying.
- **Resizing:** Changing `ocpus` or `memory_in_gbs` on `VM.Standard.A1.Flex` is an in-place update in Terraform, but OCI reboots the VM.
- **Future OpenTofu migration:** Keep HCL portable; if you migrate to OpenTofu and use S3-compatible state endpoints instead of Terraform's native `oci` backend, revisit backend configuration during migration.
