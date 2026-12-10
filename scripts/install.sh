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
# Chart 12.2.5 installs Velero 1.18.2. Bump it together with the AWS plugin in
# config/values.yaml (compatibility: https://github.com/vmware-tanzu/velero-plugin-for-aws#compatibility).
CHART_VERSION="12.2.5"

echo ">>> Adding Velero Helm repository..."
helm repo add vmware-tanzu https://vmware-tanzu.github.io/helm-charts
helm repo update

echo ">>> Installing Velero into namespace: ${NAMESPACE}..."
helm install "${RELEASE_NAME}" "${HELM_REPO}" \
  --namespace "${NAMESPACE}" \
  --create-namespace \
  --version "${CHART_VERSION}" \
  -f "${VALUES_FILE}"

echo ""
echo "✅ Velero installed successfully."
echo ""
echo "Verify the deployment:"
echo "  kubectl get pods -n ${NAMESPACE}"
echo "  velero backup-location get"
