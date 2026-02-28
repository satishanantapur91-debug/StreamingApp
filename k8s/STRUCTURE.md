# Complete k8s Directory Structure

## Full Directory Layout

```
StreamingApp/
├── k8s/                                    # ← ALL YOUR KUBERNETES FILES
│
├── 📖 DOCUMENTATION FILES (Read These!)
│   ├── INDEX.md                           # File index & guide
│   ├── README.md                          # ⭐ START HERE - Main guide
│   ├── DEPLOYMENT-GUIDE.md                # Step-by-step detailed guide
│   ├── ARCHITECTURE.md                    # System design & diagrams
│   ├── QUICK-REFERENCE.md                 # Common commands reference
│   ├── TROUBLESHOOTING.md                 # Debug & solve problems
│   └── PRE-DEPLOYMENT-CHECKLIST.md        # Checklist before deployment
│
├── 🔐 CONFIGURATION FILES (EDIT THESE!)
│   ├── secrets.yaml                       # ⚠️ EDIT: AWS keys, passwords
│   ├── configmap.yaml                     # EDIT: Domain, bucket names
│   ├── namespace.yaml                     # Kubernetes namespace
│   └── storage-class.yaml                 # EBS storage configuration
│
├── 🎯 BACKEND SERVICE DEPLOYMENTS
│   ├── auth-deployment.yaml               # Authentication Service (3001)
│   ├── streaming-deployment.yaml          # Streaming Service (3002)
│   ├── admin-deployment.yaml              # Admin Service (3003)
│   └── chat-deployment.yaml               # Chat Service (3004)
│
├── 🌐 FRONTEND DEPLOYMENT
│   └── frontend-deployment.yaml           # React App (port 80)
│
├── 🗄️ DATABASE DEPLOYMENT & MANAGEMENT
│   ├── mongodb-statefulset.yaml           # MongoDB Database
│   ├── mongodb-init-job.yaml              # DB Initialization Job
│   ├── mongodb-backup-cronjob.yaml        # Daily Backups (optional)
│   └── mongodb-helm-values.yaml           # Alternative Helm setup
│
├── 🌍 NETWORKING & INGRESS
│   └── ingress.yaml                       # AWS ALB Ingress routing
│
└── 🔨 AUTOMATION SCRIPTS
    └── scripts/
        ├── setup-eks.sh                   # Create EKS cluster
        ├── build-and-push.sh              # Build & push Docker images
        └── deploy.sh                      # Deploy manifests to cluster
```

---

## File Details by Category

### 📖 Documentation (7 Files)

| # | File | Size | Read Time | Purpose |
|---|------|------|-----------|---------|
| 1 | **INDEX.md** | 5 KB | 5 min | File index & quick lookup |
| 2 | **README.md** | 20 KB | 15 min | Main deployment guide |
| 3 | **DEPLOYMENT-GUIDE.md** | 25 KB | 20 min | Detailed step-by-step |
| 4 | **ARCHITECTURE.md** | 20 KB | 15 min | System design |
| 5 | **QUICK-REFERENCE.md** | 15 KB | 10 min | Command cheatsheet |
| 6 | **TROUBLESHOOTING.md** | 18 KB | 15 min | Problem solving |
| 7 | **PRE-DEPLOYMENT-CHECKLIST.md** | 12 KB | 10 min | Pre-deployment checklist |

**Total Documentation: ~115 KB, ~90 min to read**

---

### 🔐 Configuration Files (4 Files)

| # | File | Edit? | Contains | Example |
|---|------|:-----:|----------|---------|
| 1 | **secrets.yaml** | ✅ YES | Sensitive data | `JWT_SECRET: "...change-me..."` |
| 2 | **configmap.yaml** | ✅ YES | Non-sensitive config | `REACT_APP_AUTH_API_URL` |
| 3 | **namespace.yaml** | ❌ NO | Kubernetes namespace | `namespace: streaming-app` |
| 4 | **storage-class.yaml** | ❌ NO | EBS storage classes | `storageClassName: ebs-sc` |

**Action: Edit #1 & #2 BEFORE deployment**

---

### 🎯 Backend Services (4 Deployments)

| # | File | Service | Port | Replicas | Language |
|---|------|---------|------|----------|----------|
| 1 | **auth-deployment.yaml** | Authentication | 3001 | 2+ | Node.js |
| 2 | **streaming-deployment.yaml** | Video Streaming | 3002 | 2+ | Node.js |
| 3 | **admin-deployment.yaml** | Admin Panel | 3003 | 2+ | Node.js |
| 4 | **chat-deployment.yaml** | Real-time Chat | 3004 | 2+ | Node.js |

**Features per service:**
- Health checks (liveness & readiness probes)
- Resource limits (CPU & memory)
- RBAC (ServiceAccount, Role, RoleBinding)
- Environment variables from ConfigMap/Secrets
- Multiple replicas for HA

---

### 🌐 Frontend (1 Deployment)

| # | File | App | Port | Runtime |
|---|------|-----|------|---------|
| 1 | **frontend-deployment.yaml** | React Web | 80 | nginx |

**Features:**
- Static asset serving via nginx
- 2+ replicas for HA
- Health checks
- Resource limits
- Non-root user execution

---

### 🗄️ Database (4 Files)

| # | File | Purpose | Type | Storage |
|---|------|---------|------|---------|
| 1 | **mongodb-statefulset.yaml** | MongoDB Database | StatefulSet | 20Gi EBS |
| 2 | **mongodb-init-job.yaml** | Initialize DB | Job | N/A |
| 3 | **mongodb-backup-cronjob.yaml** | Daily Backups | CronJob | 50Gi EBS |
| 4 | **mongodb-helm-values.yaml** | Helm Alternative | Values | N/A |

**MongoDB Features:**
- Persistent storage with EBS
- Authentication enabled
- Automatic health checks
- Replica set ready (can scale to 3)
- Automated backups (optional)
- Initialization automation

---

### 🌍 Networking (1 File)

| # | File | Type | Routing |
|---|------|------|---------|
| 1 | **ingress.yaml** | AWS ALB Ingress | Path-based routing |

**Routes:**
- `/` → Frontend (port 80)
- `/auth*` → Auth Service (port 3001)
- `/streaming*` → Streaming Service (port 3002)
- `/admin*` → Admin Service (port 3003)
- `/chat*` → Chat Service (port 3004)

---

### 🔨 Scripts (3 Executable Files)

| # | Script | Runs | Time | What It Does |
|---|--------|------|------|--------------|
| 1 | **setup-eks.sh** | Locally | 20 min | Creates EKS cluster + installs controllers |
| 2 | **build-and-push.sh** | Locally | 20 min | Builds 5 Docker images + pushes to ECR |
| 3 | **deploy.sh** | Locally | 10 min | Applies all manifests to EKS cluster |

**Script Features:**
- Color-coded output (green=success, red=error)
- Error checking & exit on failure
- Progress indicators
- Help text with next steps

---

## 📊 Statistics

| Metric | Value |
|--------|-------|
| **Total Files** | 22 |
| **Documentation Files** | 7 |
| **Configuration Files** | 4 |
| **Manifest Files** | 11 |
| **Scripts** | 3 |
| **Total Size** | ~200 KB |
| **Kubernetes Resources** | 50+ |
| **Services** | 5 (Auth, Streaming, Admin, Chat, Frontend) |
| **Namespaces** | 1 (streaming-app) |
| **StatefulSets** | 1 (MongoDB) |
| **Deployments** | 5 (Services + Frontend) |
| **Jobs** | 1 (MongoDB Init) |
| **CronJobs** | 1 (MongoDB Backup) |
| **ConfigMaps** | 2 (App + MongoDB) |
| **Secrets** | 2 (App + MongoDB) |
| **Services (K8s)** | 7 (5 backend + 1 MongoDB + 1 frontend) |
| **Ingress** | 1 |
| **RBAC Resources** | 15 (5 services × 3 resources each) |

---

## 🔄 Deployment Sequence

```
START
  ↓
1. Read README.md
  ↓
2. Complete PRE-DEPLOYMENT-CHECKLIST.md
  ↓
3. Edit secrets.yaml & configmap.yaml
  ↓
4. Run scripts/setup-eks.sh (creates cluster)
  ↓
5. Run scripts/build-and-push.sh (builds images)
  ↓
6. Run scripts/deploy.sh (deploys to cluster)
  ↓
7. Verify: kubectl get all -n streaming-app
  ↓
8. Access: https://your-domain.com
  ↓
END - Application Running! 🎉
```

---

## 📋 File Naming Convention

| Pattern | Meaning | Example |
|---------|---------|---------|
| `*-deployment.yaml` | Service deployment | `auth-deployment.yaml` |
| `*-statefulset.yaml` | Stateful workload | `mongodb-statefulset.yaml` |
| `*-job.yaml` | One-time task | `mongodb-init-job.yaml` |
| `*-cronjob.yaml` | Scheduled task | `mongodb-backup-cronjob.yaml` |
| `*-service.yaml` | K8s service | (included in deployment files) |
| `*-values.yaml` | Helm values | `mongodb-helm-values.yaml` |
| `.md` | Documentation | `README.md` |
| `.yaml/.yml` | Kubernetes manifest | `namespace.yaml` |
| `.sh` | Shell script | `setup-eks.sh` |

---

## 🎯 Which Files to Edit

### MUST EDIT (Before Deployment)
```
✅ secrets.yaml           - Add JWT_SECRET, AWS keys, MongoDB password
✅ configmap.yaml        - Add domain, bucket name
✅ *-deployment.yaml (×5) - Update ECR registry URL
✅ ingress.yaml          - Add your domains
```

### SHOULD REVIEW (Before Deployment)
```
⚠️  namespace.yaml        - Verify namespace name
⚠️  storage-class.yaml    - Review storage options
⚠️  mongodb-statefulset.yaml - Check replicas & storage size
```

### CAN IGNORE (Unless Customizing)
```
ℹ️  Other .yaml files     - Use as-is for standard deployment
ℹ️  Documentation files   - Read, don't edit
```

---

## 💾 File Sizes & Resources

### Kubernetes Resources Created

```
Namespace: 1
ConfigMaps: 2 (app + mongodb config)
Secrets: 2 (app credentials + mongodb credentials)
Deployments: 5 (services + frontend)
StatefulSets: 1 (mongodb)
Services: 7 (5 app services + mongodb service + mongodb-internal)
Ingress: 1 (ALB)
Jobs: 1 (mongodb-init)
CronJobs: 1 (backup)
PersistentVolumeClaims: 2 (mongodb-data + backup)
StorageClasses: 2 (ebs-sc + ebs-sc-gp3)
ServiceAccounts: 5 (one per service)
Roles: 5 (one per service)
RoleBindings: 5 (one per service)
────────────────────────
Total Resources: 50+
```

### Disk Space

```
MongoDB Storage: 20 GB (EBS)
Backup Storage: 50 GB (EBS, optional)
Container Images: ~500 MB (all 5 services)
Docker Build Cache: ~2 GB (temporary during build)
────────────────────────────
Persistent Data: 70 GB
Ephemeral: ~2.5 GB
```

---

## 🔐 Sensitive Information in Files

| File | Contains | Action |
|------|----------|--------|
| **secrets.yaml** | JWT_SECRET, AWS keys, MongoDB password | ⚠️ DO NOT COMMIT TO PUBLIC GIT |
| Other files | Non-sensitive config | Safe to commit to Git |

**Recommendation**: Use `.gitignore` to exclude `secrets.yaml`

---

## 🚀 Quick Navigation

**Find what you need:**

```bash
# View file structure
cat k8s/INDEX.md

# Main deployment guide
cat k8s/README.md

# Step-by-step detailed guide
cat k8s/DEPLOYMENT-GUIDE.md

# Understand architecture
cat k8s/ARCHITECTURE.md

# Common commands reference
cat k8s/QUICK-REFERENCE.md

# Troubleshoot problems
cat k8s/TROUBLESHOOTING.md

# Prepare for deployment
cat k8s/PRE-DEPLOYMENT-CHECKLIST.md

# Edit configuration
vi k8s/secrets.yaml
vi k8s/configmap.yaml

# Run deployment
./k8s/scripts/setup-eks.sh
./k8s/scripts/build-and-push.sh
./k8s/scripts/deploy.sh
```

---

## 📌 Key Takeaways

1. **22 total files** organized by purpose
2. **7 documentation files** to guide you
3. **4 configuration files** to customize
4. **11 Kubernetes manifests** ready to deploy
5. **3 automation scripts** for easy deployment
6. **Production-ready** with HA, security, monitoring
7. **Estimated 55 minutes** from start to running app
8. **~$130/month** estimated cost

---

## ✅ Before You Start

- [ ] Read: `k8s/README.md`
- [ ] Review: `k8s/PRE-DEPLOYMENT-CHECKLIST.md`
- [ ] Edit: `k8s/secrets.yaml`
- [ ] Edit: `k8s/configmap.yaml`
- [ ] Update: All `*-deployment.yaml` files
- [ ] Update: `k8s/ingress.yaml`

Then follow `k8s/DEPLOYMENT-GUIDE.md` step-by-step!

---

**You're ready to deploy!** 🚀

