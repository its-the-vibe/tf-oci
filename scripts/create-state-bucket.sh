#!/usr/bin/env bash
set -euo pipefail

BUCKET_NAME="${1:-oci-tfstate}"
OCI_CONFIG="${OCI_CONFIG_FILE:-$HOME/.oci/config}"
OCI_PROFILE="${OCI_CLI_PROFILE:-DEFAULT}"

if [[ ! -f "$OCI_CONFIG" ]]; then
  echo "OCI config not found at $OCI_CONFIG" >&2
  exit 1
fi

TENANCY_OCID=$(awk -F= '/^tenancy=/{gsub(/^[[:space:]]+|[[:space:]]+$/, "", $2); print $2}' "$OCI_CONFIG")
COMPARTMENT_ID="${OCI_COMPARTMENT_OCID:-$TENANCY_OCID}"
NAMESPACE=$(oci os ns get --config-file "$OCI_CONFIG" --profile "$OCI_PROFILE" --query 'data' --raw-output)

echo "Creating bucket '$BUCKET_NAME' in namespace '$NAMESPACE' (compartment: $COMPARTMENT_ID)..."
oci os bucket create \
  --config-file "$OCI_CONFIG" \
  --profile "$OCI_PROFILE" \
  --compartment-id "$COMPARTMENT_ID" \
  --name "$BUCKET_NAME" \
  --namespace-name "$NAMESPACE" \
  --versioning Enabled

echo "Done. Update versions.tf with bucket="$BUCKET_NAME" and namespace="$NAMESPACE"."
