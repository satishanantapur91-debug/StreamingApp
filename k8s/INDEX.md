# Kubernetes Manifests & Deployment Files - Index

## 📚 Documentation Files (Read These First!)

| File | Purpose | Priority |
|------|---------|----------|
| **README.md** | Main deployment guide with step-by-step instructions | ⭐⭐⭐ START HERE |
| **DEPLOYMENT-GUIDE.md** | Complete implementation guide with all details | ⭐⭐⭐ READ NEXT |
| **ARCHITECTURE.md** | System design, networking, scaling, security | ⭐⭐ Understand Design |
| **QUICK-REFERENCE.md** | Common kubectl commands and operations | ⭐⭐ Keep Handy |
| **TROUBLESHOOTING.md** | Debug common issues and problems | ⭐ When Needed |
| **PRE-DEPLOYMENT-CHECKLIST.md** | Comprehensive checklist before deployment | ⭐⭐ Use Before Deploy |

## 🔧 Configuration Files (Edit These!)

### **⚠️ MUST EDIT BEFORE DEPLOYMENT**

| File | What to Change | Example |
|------|---|---|
| **secrets.yaml** | JWT_SECRET, MongoDB password, AWS credentials | `JWT_SECRET: "your-random-string"` |
| **configmap.yaml** | Domain names, S3 bucket name, API URLs | `AWS_S3_BUCKET: "your-bucket"` |
| **\*-deployment.yaml** (all 5) | ECR registry URL | `YOUR_ECR_REGISTRY` → your AWS account ID |
| **ingress.yaml** | Your domain names | `your-domain.com`, `api.your-domain.com` |

### **Can Use As-Is (but review)**

| File | Purpose |
|------|---------|
| **namespace.yaml** | Kubernetes namespace definition |
| **storage-class.yaml** | EBS storage classes (gp2 and gp3) |

---

## 📦 Deployment Manifests

### Backend Services

| File | Service | Port | Replicas | Database |
|------|---------|------|----------|----------|
| **auth-deployment.yaml** | Authentication | 3001 | 2+ | MongoDB |
| **streaming-deployment.yaml** | Video Streaming | 3002 | 2+ | MongoDB |
| **admin-deployment.yaml** | Admin Panel | 3003 | 2+ | MongoDB |
| **chat-deployment.yaml** | Real-time Chat | 3004 | 2+ | MongoDB |

### Frontend

| File | Purpose | Port |
|------|---------|------|
| **frontend-deployment.yaml** | React Web App | 80 |

### Database

| File | Purpose | Storage |
|------|---------|---------|
| **mongodb-statefulset.yaml** | MongoDB Database | 20Gi EBS |
| **mongodb-init-job.yaml** | Database Initialization | One-time Job |
| **mongodb-backup-cronjob.yaml** | Automated Backups | Daily at 2 AM UTC |

### Networking

| File | Purpose |
|------|---------|
| **ingress.yaml** | ALB Ingress routing |

---

## 🚀 Deployment Scripts

| Script | Purpose | Prerequisites |
|--------|---------|---------------|
| **scripts/setup-eks.sh** | Create EKS cluster | AWS account, eksctl |
| **scripts/build-and-push.sh** | Build images and push to ECR | Docker, AWS CLI |
| **scripts/deploy.sh** | Deploy all manifests to cluster | kubectl, kubeconfig |

### How to Use Scripts
```bash
# Make executable
chmod +x k8s/scripts/*.sh

# Run in order
./k8s/scripts/setup-eks.sh        # 1. Create cluster (20 min)
./k8s/scripts/build-and-push.sh   # 2. Build images (20 min)
./k8s/scripts/deploy.sh           # 3. Deploy app (10 min)
```

---

## 📋 Quick Reference by Task

### Initial Deployment
1. Read **README.md**
2. Complete **PRE-DEPLOYMENT-CHECKLIST.md**
3. Edit **secrets.yaml** and **configmap.yaml**
4. Run **scripts/setup-eks.sh**
5. Run **scripts/build-and-push.sh**
6. Run **scripts/deploy.sh**

### Understand the Architecture
- Read **ARCHITECTURE.md**
- Review **ingress.yaml**
- Review **mongodb-statefulset.yaml**

### Troubleshoot Issues
1. Check **QUICK-REFERENCE.md** for common commands
2. Review **TROUBLESHOOTING.md** for your issue
3. Check logs: `kubectl logs -f <pod> -n streaming-app`

### Day-to-Day Operations
- Use **QUICK-REFERENCE.md** for kubectl commands
- Monitor with: `kubectl get all -n streaming-app`
- Check logs: `kubectl logs -f deployment/<service> -n streaming-app`

### Scale or Update
- Edit deployment YAML files
- Run: `kubectl apply -f k8s/<file>.yaml -n streaming-app`
- Monitor: `kubectl rollout status deployment/<name> -n streaming-app`

---

## 🔐 Sensitive Files (Handle Carefully!)

- **secrets.yaml** ⚠️
  - Contains: AWS keys, passwords, JWT secret
  - **DO NOT commit to public Git**
  - **DO NOT share with others**
  - Store in private secure location
  - Consider using AWS Secrets Manager in production

---

## 📊 File Dependencies

```
setup-eks.sh
    ↓
    ├→ Creates EKS cluster
    └→ Creates kubeconfig
         ↓
    build-and-push.sh
         ├→ Builds Docker images
         └→ Pushes to ECR
              ↓
         deploy.sh
              ├→ Apply: namespace.yaml
              ├→ Apply: storage-class.yaml
              ├→ Apply: configmap.yaml
              ├→ Apply: secrets.yaml
              ├→ Apply: mongodb-statefulset.yaml
              ├→ Apply: mongodb-init-job.yaml
              ├→ Apply: *-deployment.yaml (4 services)
              ├→ Apply: frontend-deployment.yaml
              └→ Apply: ingress.yaml
                   ↓
              Running Application
              ├→ Frontend accessible at your-domain.com
              ├→ APIs at api.your-domain.com
              └→ Database persisted in EBS
```

---

## 🎯 Deployment Checklist

- [ ] AWS account created
- [ ] Tools installed (aws-cli, kubectl, helm, eksctl, docker)
- [ ] All \*.md files reviewed
- [ ] secrets.yaml edited with actual values
- [ ] configmap.yaml edited with your domain
- [ ] \*-deployment.yaml files updated with ECR registry
- [ ] ingress.yaml updated with your domains
- [ ] setup-eks.sh run successfully
- [ ] build-and-push.sh run successfully
- [ ] deploy.sh run successfully
- [ ] All pods running: `kubectl get pods -n streaming-app`
- [ ] Services accessible
- [ ] Frontend loads at your domain
- [ ] APIs responding correctly

---

## 📞 Getting Help

1. **For setup issues**: Read **DEPLOYMENT-GUIDE.md** → **QUICK-REFERENCE.md**
2. **For debugging**: Check **TROUBLESHOOTING.md**
3. **For architecture questions**: See **ARCHITECTURE.md**
4. **For command reference**: Use **QUICK-REFERENCE.md**

---

## 📝 File Descriptions

### Documentation

#### README.md
- Main deployment guide
- Prerequisites overview
- Step-by-step instructions
- Architecture explanation
- MongoDB setup options

#### DEPLOYMENT-GUIDE.md
- Complete implementation guide
- Detailed step-by-step instructions
- Configuration requirements
- Verification procedures
- Post-deployment tasks

#### ARCHITECTURE.md
- System architecture diagram
- Component descriptions
- Networking design
- Security architecture
- Scaling strategy
- Storage design
- Monitoring approach

#### QUICK-REFERENCE.md
- Common kubectl commands
- Installation instructions
- Debugging commands
- Database operations
- Performance tuning
- Cost monitoring

#### TROUBLESHOOTING.md
- Common problems and solutions
- Log analysis
- Pod debugging
- Database troubleshooting
- Network issues
- Security problems

#### PRE-DEPLOYMENT-CHECKLIST.md
- AWS setup checklist
- Tools installation checklist
- Application configuration checklist
- Kubernetes manifests checklist
- Deployment verification checklist
- Post-deployment checklist

### Configuration Files

#### secrets.yaml
```yaml
# Sensitive configuration
JWT_SECRET: "..."
MONGO_URI: "..."
AWS_ACCESS_KEY_ID: "..."
AWS_SECRET_ACCESS_KEY: "..."
MONGO_INITDB_ROOT_PASSWORD: "..."
```

#### configmap.yaml
```yaml
# Non-sensitive configuration
NODE_ENV: "production"
AWS_S3_BUCKET: "..."
REACT_APP_AUTH_API_URL: "..."
```

#### namespace.yaml
Defines `streaming-app` namespace for resource isolation

#### storage-class.yaml
Defines EBS storage classes:
- `ebs-sc`: gp2 volumes
- `ebs-sc-gp3`: gp3 volumes

### Deployment Manifests

#### auth-deployment.yaml
- Auth Service deployment (2+ replicas)
- JWT token management
- User authentication
- ClusterIP service
- RBAC setup

#### streaming-deployment.yaml
- Video Streaming Service
- S3 integration
- ClusterIP service

#### admin-deployment.yaml
- Admin management service
- Video upload/management
- ClusterIP service

#### chat-deployment.yaml
- Real-time chat service
- WebSocket support (socket.io)
- ClusterIP service

#### frontend-deployment.yaml
- React web application
- Nginx static serving
- ClusterIP service

#### mongodb-statefulset.yaml
- MongoDB database
- 1-3 replicas (configurable)
- Persistent storage (20Gi)
- Authentication enabled
- Health checks

#### mongodb-init-job.yaml
- One-time initialization job
- Creates databases
- Creates collections and indexes
- Runs after MongoDB ready

#### mongodb-backup-cronjob.yaml
- Automated daily backups
- Keeps 7 days of backups
- Persistent backup storage (50Gi)

#### ingress.yaml
- ALB Ingress routing
- Frontend routing
- API service routing
- Optional: cert-manager integration

### Helm Values

#### mongodb-helm-values.yaml
Alternative to StatefulSet using Bitnami MongoDB Helm Chart

### Scripts

#### setup-eks.sh
- Creates EKS cluster
- Installs AWS Load Balancer Controller
- Configures kubeconfig
- Automates cluster setup

#### build-and-push.sh
- Builds all 5 Docker images
- Logs into ECR
- Pushes images to ECR
- Handles all services and frontend

#### deploy.sh
- Applies all Kubernetes manifests
- Handles deployment ordering
- Waits for pods to be ready
- Provides status feedback

---

## 📈 Deployment Timeline

| Phase | Time | Task |
|-------|------|------|
| **Preparation** | 30 min | Read docs, install tools, AWS setup |
| **Cluster Creation** | 20 min | Run setup-eks.sh |
| **Image Building** | 20 min | Run build-and-push.sh |
| **Application Deploy** | 10 min | Run deploy.sh |
| **Configuration** | 10 min | Update domain, SSL/TLS |
| **Verification** | 5 min | Test endpoints |
| **Post-Deployment** | Variable | Monitoring, backups, CI/CD |
| **Total** | ~95 min | From start to production |

---

## 🎓 Learning Path

1. **Beginners**: README.md → DEPLOYMENT-GUIDE.md → QUICK-REFERENCE.md
2. **Architects**: ARCHITECTURE.md → DEPLOYMENT-GUIDE.md
3. **Operations**: QUICK-REFERENCE.md + TROUBLESHOOTING.md
4. **DevOps**: All documentation + Script customization

---

**Last Updated**: March 2026
**Kubernetes Version**: 1.28+
**EKS Version**: Latest
**MongoDB**: 6.0+

