#!/bin/bash
# ============================================================
# upgrade.sh — Upgrade Velero Helm release
# ============================================================

set -euo pipefail

NAMESPACE="velero"
RELEASE_NAME="velero"
HELM_REPO="vmware-tanzu/velero"
VALUES_FILE="config/values.yaml"
# Chart 12.2.5 installs Velero 1.18.2. Bump it together with the AWS plugin in
# config/values.yaml (compatibility: https://github.com/vmware-tanzu/velero-plugin-for-aws#compatibility).
CHART_VERSION="12.2.5"

echo ">>> Updating Helm repository..."
helm repo update

echo ">>> Upgrading Velero release..."
helm upgrade "${RELEASE_NAME}" "${HELM_REPO}" \
  --namespace "${NAMESPACE}" \
  --version "${CHART_VERSION}" \
  -f "${VALUES_FILE}"

echo ""
echo "✅ Velero upgraded successfully."
echo "   kubectl rollout status deployment/velero -n ${NAMESPACE}"
