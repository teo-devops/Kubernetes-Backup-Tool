# 🛡️ Velero + External MinIO — Kubernetes Backup Tool

Deploy **Velero** on any Kubernetes cluster using an **external MinIO** instance as the S3-compatible backup backend.

This tool uses **fsBackup via Node Agent** — no cloud provider, no CSI snapshots required. Works on bare-metal, k3s, kubeadm, RKE2, and more.

---

## 📐 Architecture

```
Kubernetes Cluster
┌─────────────────────────────────────┐
│  Velero (Deployment)                │
│  Node Agent (DaemonSet, per node)   │
│    └── reads PVC data from disk     │
└──────────────┬──────────────────────┘
               │ S3 API (HTTP/HTTPS)
               ▼
   External MinIO Instance
   └── bucket: velero/
```

**Two backup strategies included:**

| Schedule | Target | Method | Retention |
|---|---|---|---|
| `apps-backup` (weekly) | App namespaces + PVCs | fsBackup (Node Agent) | 14 days |
| `cluster-config` (daily) | CRDs, ClusterRoles, StorageClasses | Config only | 30 days |

---

## ✅ Prerequisites

| Requirement | Notes |
|---|---|
| Kubernetes cluster | Any distribution |
| Helm 3 | `helm version` |
| `kubectl` | Configured and pointing to the cluster |
| External MinIO | Accessible from the cluster nodes |
| MinIO bucket | Create a bucket named `velero` (or your preferred name) |
| Velero CLI *(optional)* | For backup/restore operations |

---

## 🚀 Quick Start

### 1. Clone the repository

```bash
git clone https://github.com/<your-org>/velero-k8s-minio.git
cd velero-k8s-minio
```

### 2. Configure your values

Edit `config/values.yaml` and replace the placeholders:

```yaml
# MinIO URL (reachable from inside the cluster)
s3Url: http://<MINIO_IP>:<PORT>
publicUrl: http://<MINIO_IP>:<PORT>

# MinIO credentials
aws_access_key_id=<MINIO_ACCESS_KEY>
aws_secret_access_key=<MINIO_SECRET_KEY>
```

Also update the namespace lists under `schedules` to match your environment.

### 3. Install

```bash
chmod +x scripts/*.sh
./scripts/install.sh
```

### 4. Verify

```bash
kubectl get pods -n velero
velero backup-location get
```

Expected output:
```
NAME      PROVIDER   BUCKET/PREFIX   PHASE       LAST VALIDATED
default   aws        velero          Available   ...
```

---

## ⚙️ Configuration Reference

### `config/values.yaml` key sections

#### MinIO connection (`configuration.backupStorageLocation`)

```yaml
config:
  region: minio              # Any string works for MinIO
  s3ForcePathStyle: "true"   # Always required for MinIO
  s3Url: http://<IP>:<PORT>
  publicUrl: http://<IP>:<PORT>
```

#### Node Agent (fsBackup)

```yaml
deployNodeAgent: true

nodeAgent:
  podVolumePath: /var/lib/kubelet/pods
  # For k3s:
  # podVolumePath: /var/lib/rancher/k3s/agent/kubelet/pods
```

#### Schedules

```yaml
schedules:
  apps-backup:
    schedule: "0 2 * * 0"          # Cron expression
    template:
      ttl: "336h"                  # Retention period
      defaultVolumesToFsBackup: true
      includedNamespaces:
        - my-app
```

---

## 📋 Scripts

| Script | Description |
|---|---|
| `scripts/install.sh` | Add Helm repo and install Velero |
| `scripts/upgrade.sh` | Upgrade existing Velero release |
| `scripts/uninstall.sh` | Remove Velero from the cluster (MinIO data is preserved) |

---

## 🔧 Common Operations (Velero CLI)

```bash
# List all backups
velero backup get

# Trigger a manual backup
velero backup create my-manual-backup --include-namespaces my-app

# Check backup details
velero backup describe my-manual-backup --details

# Restore from a backup
velero restore create --from-backup my-manual-backup

# Check backup schedules
velero schedule get

# View logs
velero backup logs my-manual-backup
```

---

## 🧩 Design Decisions

**Why fsBackup instead of CSI snapshots?**
- Works on bare-metal and on-prem clusters without cloud provider integrations
- Compatible with Longhorn, local-path, NFS, and other storage backends
- No `EnableCSI` feature flag required — avoids conflicts with `defaultVolumesToFsBackup`

**Why two schedules?**
- Separating application data (PVCs) from cluster configuration allows independent retention policies and reduces backup size for daily runs

**Why external MinIO?**
- Decouples backup storage from the cluster — if the cluster fails, MinIO remains accessible
- MinIO provides an S3-compatible API, so the standard Velero AWS plugin works without modification

---

## 📁 Project Structure

```
velero-k8s-minio/
├── config/
│   └── values.yaml       # Helm values (edit before deploying)
├── scripts/
│   ├── install.sh        # Install Velero via Helm
│   ├── upgrade.sh        # Upgrade Velero
│   └── uninstall.sh      # Remove Velero from the cluster
└── README.md
```

---

## 🤝 Contributing

Contributions are welcome! Feel free to open issues or pull requests for:
- Support for additional storage backends
- HTTPS/TLS MinIO configuration examples
- Multi-cluster setups
- Monitoring/alerting integration

---

## 📄 License

MIT License — use freely, attribution appreciated.
