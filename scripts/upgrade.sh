#!/bin/bash
# ============================================================
# upgrade.sh — Upgrade Velero Helm release
# ============================================================

set -euo pipefail

NAMESPACE="velero"
RELEASE_NAME="velero"
HELM_REPO="vmware-tanzu/velero"
VALUES_FILE="config/values.yaml"

echo ">>> Updating Helm repository..."
helm repo update

echo ">>> Upgrading Velero release..."
helm upgrade "${RELEASE_NAME}" "${HELM_REPO}" \
  --namespace "${NAMESPACE}" \
  -f "${VALUES_FILE}"

echo ""
echo "✅ Velero upgraded successfully."
echo "   kubectl rollout status deployment/velero -n ${NAMESPACE}"
