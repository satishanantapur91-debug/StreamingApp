# EKS Deployment - Complete Implementation Guide

## Table of Contents
1. [Quick Start](#quick-start)
2. [Detailed Steps](#detailed-steps)
3. [File Structure](#file-structure)
4. [Configuration](#configuration)
5. [Deployment](#deployment)
6. [Verification](#verification)
7. [Next Steps](#next-steps)

---

## Quick Start

### Prerequisites Check
```bash
# Verify all tools are installed
aws --version        # AWS CLI v2
kubectl version      # Kubernetes 1.28+
helm version        # Helm 3.x
eksctl version      # eksctl
docker --version    # Docker
```

### 5-Minute Setup
```bash
# 1. Set environment variables
export AWS_REGION=us-east-1
export AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
export EKS_CLUSTER_NAME=streaming-app-cluster
export ECR_REGISTRY=$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com

# 1. Set environment variables
export AWS_REGION=us-east-1
export AWS_ACCOUNT_ID=975050024946
export EKS_CLUSTER_NAME=streaming-app-cluster
export ECR_REGISTRY=975050024946.dkr.ecr.us-east-1.amazonaws.com
#export AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo $AWS_REGION
echo $AWS_ACCOUNT_ID
echo $EKS_CLUSTER_NAME
echo $ECR_REGISTRY

# 2. Create EKS cluster (10-15 minutes)
chmod +x k8s/scripts/setup-eks.sh
./k8s/scripts/setup-eks.sh

# 3. Update configuration files (5 minutes)
# Edit these files with your actual values:
vi k8s/secrets.yaml           # Add AWS credentials, JWT secret, MongoDB password
vi k8s/configmap.yaml         # Add your domain name, bucket name
vi k8s/*-deployment.yaml      # Update ECR_REGISTRY in image paths

# 4. Build and push Docker images (20 minutes)
chmod +x k8s/scripts/build-and-push.sh
./k8s/scripts/build-and-push.sh

# 5. Deploy application (10 minutes)
chmod +x k8s/scripts/deploy.sh
./k8s/scripts/deploy.sh

# 6. Verify deployment (5 minutes)
kubectl get all -n streaming-app
kubectl get ingress -n streaming-app
```

**Total Time: ~45-60 minutes**

---

## Detailed Steps

### Step 1: AWS Account Setup

#### 1.1 Create AWS Account
- Go to https://aws.amazon.com
- Create new account or use existing
- Set up billing alerts

#### 1.2 Create IAM User
```bash
# Create programmatic user
aws iam create-user --user-name eks-deployment
aws iam attach-user-policy --user-name eks-deployment \
  --policy-arn arn:aws:iam::aws:policy/AdministratorAccess

# Create access keys
aws iam create-access-key --user-name eks-deployment

# Configure AWS CLI
aws configure
# Enter:
# - AWS Access Key ID: xxxxx
# - AWS Secret Access Key: xxxxx
# - Default region: us-east-1
# - Default output format: json
```

#### 1.3 Verify AWS Access
```bash
aws sts get-caller-identity
# Output: { "UserId": "...", "Account": "123456789012", "Arn": "..." }
```

### Step 2: EKS Cluster Creation

#### 2.1 Create Cluster
```bash
# Option A: Using script (recommended)
chmod +x k8s/scripts/setup-eks.sh
AWS_REGION=us-east-1 \
EKS_CLUSTER_NAME=streaming-app-cluster \
./k8s/scripts/setup-eks.sh

# Option B: Using eksctl command directly
eksctl create cluster \
  --name streaming-app-cluster \
  --region us-east-1 \
  --nodegroup-name standard-nodes \
  --node-type t3.medium \
  --nodes 2 \
  --nodes-min 1 \
  --nodes-max 4 \
  --managed \
  --with-oidc
```

**Time: 15-20 minutes**

#### 2.2 Verify Cluster
```bash
kubectl cluster-info
kubectl get nodes
# Output: 2+ nodes in Ready state
```

### Step 3: Create Docker Images

#### 3.1 Optimize Dockerfiles (Optional)

The provided Dockerfiles are already optimized. If you want further optimization:

**Auth Service Example (multi-stage build)**
```dockerfile
# Stage 1: Dependencies
FROM node:18-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production

# Stage 2: Runtime
FROM node:18-alpine
RUN addgroup -g 1001 -S nodejs
RUN adduser -S nodejs -u 1001
WORKDIR /app
COPY --from=builder --chown=nodejs:nodejs /app/node_modules ./node_modules
COPY --chown=nodejs:nodejs . .
USER nodejs
EXPOSE 3001
CMD ["node", "index.js"]
```

#### 3.2 Build Images Locally
```bash
# Test building each image locally
cd backend/authService
docker build -t authservice:test .
docker run -p 3001:3001 authservice:test
# Test at http://localhost:3001/health
```

#### 3.3 Create ECR Repositories
```bash
AWS_REGION=us-east-1

# Create repositories
for service in authservice streamingservice adminservice chatservice frontend; do
  aws ecr create-repository \
    --repository-name $service \
    --region $AWS_REGION
done
```

#### 3.4 Push to ECR
```bash
# Option A: Using script
chmod +x k8s/scripts/build-and-push.sh
./k8s/scripts/build-and-push.sh

# Option B: Manual
aws ecr get-login-password --region us-east-1 | \
  docker login --username AWS --password-stdin YOUR_REGISTRY

docker build -t $ECR_REGISTRY/authservice:latest backend/authService
docker push $ECR_REGISTRY/authservice:latest
# Repeat for other services...
```

**Time: 15-20 minutes**

### Step 4: Configure Kubernetes Resources

#### 4.1 Update Secrets
```bash
# Edit k8s/secrets.yaml
vi k8s/secrets.yaml

# Update these values:
JWT_SECRET: "generate-random-string-e.g.-$(openssl rand -base64 32)"
MONGO_INITDB_ROOT_PASSWORD: "your-secure-password"
MONGO_URI: "mongodb://mongoroot:password@mongodb:27017/streamingapp?authSource=admin"
AWS_ACCESS_KEY_ID: "your-aws-key"
AWS_SECRET_ACCESS_KEY: "your-aws-secret"
```

#### 4.2 Update ConfigMap
```bash
# Edit k8s/configmap.yaml
vi k8s/configmap.yaml

# Update these values:
AWS_S3_BUCKET: "your-bucket-name"
REACT_APP_AUTH_API_URL: "https://api.your-domain.com/auth"
REACT_APP_STREAMING_API_URL: "https://api.your-domain.com/streaming"
REACT_APP_ADMIN_API_URL: "https://api.your-domain.com/admin"
REACT_APP_CHAT_API_URL: "https://api.your-domain.com/chat"
REACT_APP_CHAT_SOCKET_URL: "wss://api.your-domain.com"
```

#### 4.3 Update Deployment Manifests
```bash
# Update ECR registry URL in all deployments
# Replace: YOUR_ECR_REGISTRY/service:latest
# With: 123456789012.dkr.ecr.us-east-1.amazonaws.com/service:latest

for file in k8s/*-deployment.yaml; do
  sed -i "s|YOUR_ECR_REGISTRY|$ECR_REGISTRY|g" $file
done

# Verify
grep -r "YOUR_ECR_REGISTRY" k8s/
# Should return empty (all replaced)
```

#### 4.4 Choose MongoDB Strategy

**Option A: Self-Hosted MongoDB (included in manifests)**
- Included in `k8s/mongodb-statefulset.yaml`
- No additional setup needed
- Requires EBS storage (cost: ~$1-2/month)
- Data persists even if pods restart

**Option B: MongoDB Atlas (Recommended for Production)**

1. Create account at https://www.mongodb.com/cloud/atlas
2. Create free cluster
3. Create database user
4. Get connection string
5. Add to secrets:
   ```yaml
   MONGO_URI: "mongodb+srv://user:password@cluster.mongodb.net/streamingapp"
   ```
6. Skip MongoDB StatefulSet deployment

### Step 5: Deploy Application

#### 5.1 Apply Configurations
```bash
# Create namespace
kubectl create namespace streaming-app

# Apply manifests in order
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/storage-class.yaml
kubectl apply -f k8s/configmap.yaml -n streaming-app
kubectl apply -f k8s/secrets.yaml -n streaming-app
```

#### 5.2 Deploy MongoDB
```bash
# Option A: Self-hosted StatefulSet
kubectl apply -f k8s/mongodb-statefulset.yaml -n streaming-app
kubectl wait --for=condition=ready pod -l app=mongodb \
  -n streaming-app --timeout=300s

# Option B: Using Helm (if installed)
helm repo add bitnami https://charts.bitnami.com/bitnami
helm install mongodb bitnami/mongodb \
  -n streaming-app \
  -f k8s/mongodb-helm-values.yaml
```

#### 5.3 Deploy Backend Services
```bash
# Apply all backend deployments
kubectl apply -f k8s/auth-deployment.yaml -n streaming-app
kubectl apply -f k8s/streaming-deployment.yaml -n streaming-app
kubectl apply -f k8s/admin-deployment.yaml -n streaming-app
kubectl apply -f k8s/chat-deployment.yaml -n streaming-app

# Wait for deployments
kubectl wait --for=condition=available --timeout=300s \
  deployment/auth-deployment \
  deployment/streaming-deployment \
  deployment/admin-deployment \
  deployment/chat-deployment \
  -n streaming-app
```

#### 5.4 Deploy Frontend
```bash
kubectl apply -f k8s/frontend-deployment.yaml -n streaming-app

# Wait for frontend
kubectl wait --for=condition=available --timeout=300s \
  deployment/frontend-deployment \
  -n streaming-app
```

#### 5.5 Setup Ingress
```bash
# Update domain in k8s/ingress.yaml first
vi k8s/ingress.yaml
# Replace: "your-domain.com" and "api.your-domain.com"

# Deploy ingress
kubectl apply -f k8s/ingress.yaml -n streaming-app

# Get ALB DNS
kubectl get ingress -n streaming-app
# Note the ADDRESS (ALB DNS name)
```

**Time: 10-15 minutes**

### Step 6: Configure Domain & DNS

#### 6.1 Domain Registration (if needed)
- Buy domain from Route53, GoDaddy, Namecheap, etc.
- Configure nameservers to point to Route53 (if using Route53)

#### 6.2 Create Route53 Records
```bash
# Create Alias record pointing to ALB
# In AWS Console:
# - Hosted Zone: your-domain.com
# - Create Record:
#   - Name: your-domain.com
#   - Type: A (Alias)
#   - Alias Target: ALB DNS name
# - Create Record:
#   - Name: api.your-domain.com
#   - Type: A (Alias)
#   - Alias Target: ALB DNS name (same ALB, different path routing)
```

#### 6.3 Configure SSL/TLS (Optional but Recommended)
```bash
# Option A: Using ACM (AWS Certificate Manager)
# - Request certificate in ACM console
# - Add to ALB in Ingress annotation:
#   alb.ingress.kubernetes.io/certificate-arn: arn:aws:acm:...

# Option B: Using cert-manager with Let's Encrypt
# Install cert-manager
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.13.0/cert-manager.yaml

# Create ClusterIssuer for Let's Encrypt
kubectl apply -f - <<EOF
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: letsencrypt-prod
spec:
  acme:
    server: https://acme-v02.api.letsencrypt.org/directory
    email: your-email@example.com
    privateKeySecretRef:
      name: letsencrypt-prod
    solvers:
    - http01:
        ingress:
          class: alb
EOF
```

---

## File Structure

```
k8s/
├── README.md                          # Main deployment guide
├── QUICK-REFERENCE.md                 # Common commands
├── TROUBLESHOOTING.md                 # Debugging guide
├── ARCHITECTURE.md                    # System architecture
├── PRE-DEPLOYMENT-CHECKLIST.md       # Checklist before deployment
│
├── namespace.yaml                     # Kubernetes namespace
├── configmap.yaml                     # Non-sensitive configuration
├── secrets.yaml                       # Sensitive data (EDIT THIS!)
├── storage-class.yaml                 # EBS storage classes
│
├── mongodb-statefulset.yaml           # MongoDB deployment
├── mongodb-init-job.yaml              # Database initialization
├── mongodb-helm-values.yaml           # Helm values (if using Helm)
├── mongodb-backup-cronjob.yaml        # Automated backups
│
├── auth-deployment.yaml               # Auth Service
├── streaming-deployment.yaml          # Streaming Service
├── admin-deployment.yaml              # Admin Service
├── chat-deployment.yaml               # Chat Service
├── frontend-deployment.yaml           # Frontend React app
│
├── ingress.yaml                       # ALB Ingress configuration
│
└── scripts/
    ├── setup-eks.sh                   # Create EKS cluster
    ├── build-and-push.sh              # Build and push images
    └── deploy.sh                      # Deploy all manifests
```

---

## Configuration

### Minimal Required Changes

Before deployment, **you MUST** edit:

1. **k8s/secrets.yaml**
   ```yaml
   JWT_SECRET: "change-me-to-random-string"
   MONGO_INITDB_ROOT_PASSWORD: "change-me-to-secure-password"
   AWS_ACCESS_KEY_ID: "your-aws-key"
   AWS_SECRET_ACCESS_KEY: "your-aws-secret"
   ```

2. **k8s/configmap.yaml**
   ```yaml
   AWS_S3_BUCKET: "your-bucket-name"
   REACT_APP_AUTH_API_URL: "https://api.your-domain.com/auth"
   # ... other URLs
   ```

3. **k8s/*-deployment.yaml** (all 5 files)
   ```yaml
   image: YOUR_ECR_REGISTRY/authservice:latest
   # Replace YOUR_ECR_REGISTRY with your actual registry
   ```

4. **k8s/ingress.yaml**
   ```yaml
   host: "your-domain.com"
   host: "api.your-domain.com"
   # Replace with your actual domains
   ```

---

## Deployment

### Step-by-Step Deployment

```bash
# 1. Verify cluster is ready
kubectl cluster-info
kubectl get nodes

# 2. Apply manifests in order
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/storage-class.yaml
kubectl apply -f k8s/configmap.yaml -n streaming-app
kubectl apply -f k8s/secrets.yaml -n streaming-app

# 3. Deploy MongoDB
kubectl apply -f k8s/mongodb-statefulset.yaml -n streaming-app
sleep 30
kubectl apply -f k8s/mongodb-init-job.yaml -n streaming-app

# 4. Deploy services
kubectl apply -f k8s/auth-deployment.yaml -n streaming-app
kubectl apply -f k8s/streaming-deployment.yaml -n streaming-app
kubectl apply -f k8s/admin-deployment.yaml -n streaming-app
kubectl apply -f k8s/chat-deployment.yaml -n streaming-app

# 5. Deploy frontend
kubectl apply -f k8s/frontend-deployment.yaml -n streaming-app

# 6. Deploy ingress
kubectl apply -f k8s/ingress.yaml -n streaming-app

# 7. Monitor progress
kubectl get all -n streaming-app -w
```

---

## Verification

### Health Checks

```bash
# Check all pods are running
kubectl get pods -n streaming-app
# Expected: All pods in Running state

# Check services are accessible
kubectl get svc -n streaming-app
# Expected: All services have ClusterIP

# Check ingress
kubectl get ingress -n streaming-app
# Expected: Ingress has ADDRESS (ALB DNS)

# Check MongoDB is initialized
kubectl logs job/mongodb-init -n streaming-app
# Expected: "Database initialization completed"

# Test a pod
kubectl exec -it <pod-name> -n streaming-app -- /bin/sh
# Inside pod: curl http://localhost:3001/health (for auth-service)
```

### Manual Testing

```bash
# Port-forward to test locally
kubectl port-forward svc/frontend-service 8080:80 -n streaming-app
# Access: http://localhost:8080

kubectl port-forward svc/auth-service 3001:3001 -n streaming-app
# Test: curl http://localhost:3001/health

# Test from within cluster
kubectl exec -it <frontend-pod> -n streaming-app -- /bin/sh
# Inside: wget http://auth-service:3001/health
```

### Production Verification

1. Access frontend at https://your-domain.com
2. Test login functionality
3. Test video upload (admin)
4. Test video streaming
5. Test real-time chat
6. Check CloudWatch logs
7. Monitor resource usage

---

## Next Steps

### Immediately After Deployment

1. **Setup Monitoring**
   ```bash
   # Enable CloudWatch Container Insights
   # - View metrics in CloudWatch console
   # - Create dashboards
   # - Configure alarms
   ```

2. **Configure Backups**
   ```bash
   # For self-hosted MongoDB
   kubectl apply -f k8s/mongodb-backup-cronjob.yaml -n streaming-app
   
   # For MongoDB Atlas
   # - Automated backups enabled by default
   ```

3. **Test Disaster Recovery**
   ```bash
   # Delete a pod and verify it restarts
   kubectl delete pod <pod-name> -n streaming-app
   
   # Verify pod count returns to desired state
   kubectl get pods -n streaming-app -w
   ```

4. **Setup CI/CD (Optional)**
   - Create GitHub Actions workflow
   - Automate image builds on commits
   - Automate deployments to EKS

### Within 1 Week

- [ ] Load testing (simulate users)
- [ ] Security audit
- [ ] Performance tuning
- [ ] Documentation updates
- [ ] Team training on operations

### Within 1 Month

- [ ] Enable horizontal pod autoscaling
- [ ] Configure cost monitoring
- [ ] Setup additional monitoring (Prometheus/Grafana)
- [ ] Implement CI/CD pipeline
- [ ] Create runbooks for common tasks
- [ ] Schedule disaster recovery drills

### Ongoing

- [ ] Monitor application logs daily
- [ ] Review resource usage weekly
- [ ] Update dependencies monthly
- [ ] Security patches immediately
- [ ] Capacity planning quarterly

---

## Support & Resources

### Documentation
- [AWS EKS User Guide](https://docs.aws.amazon.com/eks/)
- [Kubernetes Official Docs](https://kubernetes.io/docs/)
- [MongoDB Documentation](https://docs.mongodb.com/)
- [Helm Documentation](https://helm.sh/docs/)

### Tools & CLI References
- [kubectl Cheatsheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)
- [AWS CLI Reference](https://docs.aws.amazon.com/cli/latest/reference/)

### Helpful Commands
```bash
# See all documents in this folder
ls -la k8s/*.md

# View README
cat k8s/README.md

# View quick reference
cat k8s/QUICK-REFERENCE.md

# View architecture
cat k8s/ARCHITECTURE.md

# Check troubleshooting guide
cat k8s/TROUBLESHOOTING.md
```

---

## Common Issues & Solutions

### Issue: ImagePullBackOff
**Solution**: Update ECR registry URL in deployment manifests

### Issue: MongoDB Connection Refused
**Solution**: Wait for MongoDB StatefulSet to be ready (`kubectl wait`)

### Issue: Pods Pending
**Solution**: Check node resources (`kubectl top nodes`)

### Issue: ALB not created
**Solution**: Install AWS Load Balancer Controller

For more issues, see **TROUBLESHOOTING.md**

---

## Cleanup (if needed)

```bash
# Delete deployment (keep data)
kubectl delete namespace streaming-app

# Delete cluster
eksctl delete cluster --name streaming-app-cluster --region us-east-1

# Delete ECR repositories
aws ecr delete-repository --repository-name authservice --force --region us-east-1
# Repeat for other repositories...

# Delete S3 bucket (if empty)
aws s3 rb s3://your-bucket-name
```

---

**Good luck with your deployment! 🚀**

For detailed information, refer to the individual documentation files in this directory.

