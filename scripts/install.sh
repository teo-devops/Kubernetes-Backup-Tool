#!/bin/bash
# ============================================================
# install.sh — Deploy Velero with external MinIO via Helm
# ============================================================
# Prerequisites:
#   - kubectl configured and pointing to the target cluster
#   - Helm 3 installed
#   - MinIO bucket "velero" already created
#   - config/values.yaml edited with your MinIO URL and credentials
# ============================================================

set -euo pipefail

NAMESPACE="velero"
RELEASE_NAME="velero"
HELM_REPO="vmware-tanzu/velero"
VALUES_FILE="config/values.yaml"

echo ">>> Adding Velero Helm repository..."
helm repo add vmware-tanzu https://vmware-tanzu.github.io/helm-charts
helm repo update

echo ">>> Installing Velero into namespace: ${NAMESPACE}..."
helm install "${RELEASE_NAME}" "${HELM_REPO}" \
  --namespace "${NAMESPACE}" \
  --create-namespace \
  -f "${VALUES_FILE}"

echo ""
echo "✅ Velero installed successfully."
echo ""
echo "Verify the deployment:"
echo "  kubectl get pods -n ${NAMESPACE}"
echo "  velero backup-location get"
