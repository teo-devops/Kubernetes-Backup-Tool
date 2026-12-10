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
# CRDs shipped by chart 12.2.5 (helm show crds), plus resticrepositories from
# Velero < 1.10, so clusters upgraded from old versions are cleaned too.
kubectl delete crds \
  backuprepositories.velero.io \
  backups.velero.io \
  backupstoragelocations.velero.io \
  datadownloads.velero.io \
  datauploads.velero.io \
  deletebackuprequests.velero.io \
  downloadrequests.velero.io \
  podvolumebackups.velero.io \
  podvolumerestores.velero.io \
  restores.velero.io \
  schedules.velero.io \
  serverstatusrequests.velero.io \
  volumesnapshotlocations.velero.io \
  resticrepositories.velero.io \
  --ignore-not-found

echo ""
echo "✅ Velero removed from the cluster."
echo "   Backups in MinIO are preserved."
