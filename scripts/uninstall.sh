#!/bin/bash
# ============================================================
# uninstall.sh — Remove Velero from the cluster
# ============================================================
# WARNING: This deletes all Velero resources and the namespace.
# Backups stored in MinIO are NOT deleted by this script.
# ============================================================

set -euo pipefail

NAMESPACE="velero"
RELEASE_NAME="velero"

echo ">>> Uninstalling Velero Helm release..."
helm uninstall "${RELEASE_NAME}" --namespace "${NAMESPACE}" || true

echo ">>> Deleting namespace: ${NAMESPACE}..."
kubectl delete namespace "${NAMESPACE}" --ignore-not-found

echo ">>> Removing Velero CRDs..."
kubectl delete crds \
  backups.velero.io \
  backupstoragelocations.velero.io \
  deletebackuprequests.velero.io \
  downloadrequests.velero.io \
  podvolumebackups.velero.io \
  podvolumerestores.velero.io \
  resticrepositories.velero.io \
  restores.velero.io \
  schedules.velero.io \
  serverstatusrequests.velero.io \
  volumesnapshotlocations.velero.io \
  --ignore-not-found

echo ""
echo "✅ Velero removed from the cluster."
echo "   Backups in MinIO are preserved."
