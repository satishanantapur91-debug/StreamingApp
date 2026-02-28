# EKS Deployment Guide for Streaming App

This directory contains all Kubernetes manifests for deploying the streaming application to AWS EKS with MongoDB.

## Prerequisites

1. **AWS Account** with appropriate permissions
2. **EKS Cluster** (1.28+) already created
3. **kubectl** configured to access your EKS cluster
4. **Docker** installed locally
5. **Helm 3.x** installed
6. **AWS CLI v2** configured with credentials

## Directory Structure

```
k8s/
├── namespace.yaml              # Kubernetes namespace
├── configmap.yaml              # Non-sensitive environment variables
├── secrets/
│   └── secrets.yaml            # Sensitive data (AWS credentials, JWT secret, MongoDB credentials)
├── mongodb/
│   ├── mongodb-secret.yaml     # MongoDB credentials
│   ├── mongodb-pvc.yaml        # Persistent volume claim for MongoDB data
│   └── mongodb-statefulset.yaml # MongoDB StatefulSet (if using self-hosted)
├── backend/
│   ├── auth-deployment.yaml    # authService deployment
│   ├── streaming-deployment.yaml
│   ├── admin-deployment.yaml
│   ├── chat-deployment.yaml
│   └── backend-services.yaml   # All backend service definitions
├── frontend/
│   ├── frontend-deployment.yaml
│   └── frontend-service.yaml
├── ingress/
│   └── ingress.yaml            # ALB Ingress Controller configuration
├── storage/
│   └── storage-class.yaml      # EBS storage class configuration
└── scripts/
    ├── setup-eks.sh            # EKS cluster setup script
    ├── build-and-push.sh       # Build and push Docker images to ECR
    └── deploy.sh               # Deploy all manifests to EKS

```

## Quick Start

### Step 1: Set Up AWS Environment

```bash
# Set these variables
export AWS_REGION=us-east-1
export ECR_REGISTRY=YOUR_ACCOUNT_ID.dkr.ecr.${AWS_REGION}.amazonaws.com
export EKS_CLUSTER_NAME=streaming-app-cluster
export EKS_CLUSTER_REGION=us-east-1
```

### Step 2: Create EKS Cluster (if not already created)

```bash
# Using eksctl (recommended)
eksctl create cluster \
  --name $EKS_CLUSTER_NAME \
  --region $EKS_CLUSTER_REGION \
  --nodegroup-name standard-nodes \
  --node-type t3.medium \
  --nodes 2 \
  --nodes-min 1 \
  --nodes-max 4

# Update kubeconfig
aws eks update-kubeconfig --name $EKS_CLUSTER_NAME --region $EKS_CLUSTER_REGION
```

### Step 3: Create ECR Repositories

```bash
aws ecr create-repository --repository-name authservice --region $AWS_REGION
aws ecr create-repository --repository-name streamingservice --region $AWS_REGION
aws ecr create-repository --repository-name adminservice --region $AWS_REGION
aws ecr create-repository --repository-name chatservice --region $AWS_REGION
aws ecr create-repository --repository-name frontend --region $AWS_REGION
```

### Step 4: Build and Push Docker Images

```bash
# Login to ECR
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin $ECR_REGISTRY

# Build and push each service
cd backend/authService
docker build -t $ECR_REGISTRY/authservice:latest .
docker push $ECR_REGISTRY/authservice:latest

# Repeat for other services...
```

### Step 5: Configure Secrets

Update `k8s/secrets/secrets.yaml` with your actual values:

```bash
kubectl create namespace streaming-app

# Create secrets
kubectl apply -f k8s/secrets/secrets.yaml -n streaming-app
```

### Step 6: Deploy MongoDB

**Option A: MongoDB Atlas (Recommended for Production)**

1. Create a cluster on [MongoDB Atlas](https://www.mongodb.com/cloud/atlas)
2. Get connection string
3. Update `MONGO_URI` in secrets

**Option B: Self-Hosted in EKS**

```bash
# Add Bitnami Helm repo
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update

# Install MongoDB
helm install mongodb bitnami/mongodb \
  --namespace streaming-app \
  --set auth.rootPassword=your-secure-password \
  --set persistence.size=10Gi \
  --set persistence.storageClassName=ebs-sc
```

### Step 7: Deploy Application

```bash
# Create namespace
kubectl create namespace streaming-app

# Apply manifests
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/storage/storage-class.yaml
kubectl apply -f k8s/configmap.yaml -n streaming-app
kubectl apply -f k8s/secrets/secrets.yaml -n streaming-app
kubectl apply -f k8s/mongodb/ -n streaming-app
kubectl apply -f k8s/backend/ -n streaming-app
kubectl apply -f k8s/frontend/ -n streaming-app
kubectl apply -f k8s/ingress/ -n streaming-app
```

### Step 8: Verify Deployment

```bash
# Check all resources
kubectl get all -n streaming-app

# Check pods status
kubectl get pods -n streaming-app -w

# Check services
kubectl get svc -n streaming-app

# Check ingress
kubectl get ingress -n streaming-app

# Tail logs
kubectl logs -f deployment/auth-deployment -n streaming-app
```

## MongoDB Setup Options

### Option 1: MongoDB Atlas (Recommended)

**Pros:**
- Fully managed by MongoDB
- Automatic backups and failover
- Better security (no server management)
- Easier scaling

**Cons:**
- Cost (free tier available)

**Setup:**
1. Create account at https://www.mongodb.com/cloud/atlas
2. Create a cluster
3. Create database user
4. Whitelist EKS node IPs (or use VPC peering)
5. Get connection string: `mongodb+srv://user:password@cluster.mongodb.net/dbname`

### Option 2: Self-Hosted MongoDB on EKS (via Helm)

```bash
# Install using Bitnami Helm chart
helm install mongodb bitnami/mongodb \
  --namespace streaming-app \
  -f k8s/mongodb/helm-values.yaml
```

### Option 3: Self-Hosted MongoDB (Manual StatefulSet)

Use `k8s/mongodb/mongodb-statefulset.yaml` for complete control.

## Environment Variables

### ConfigMap Variables (Non-Sensitive)

```yaml
PORT: "3001"
NODE_ENV: "production"
MONGO_DB: "streamingapp"
AWS_REGION: "us-east-1"
AWS_S3_BUCKET: "your-bucket-name"
```

### Secret Variables (Sensitive)

```yaml
JWT_SECRET: "your-jwt-secret"
MONGO_URI: "mongodb://..."
AWS_ACCESS_KEY_ID: "xxx"
AWS_SECRET_ACCESS_KEY: "xxx"
```

## Networking

### Backend Services

- **authService**: ClusterIP service (internal only)
- **streamingService**: ClusterIP service
- **adminService**: ClusterIP service
- **chatService**: ClusterIP service

### Frontend

- **Exposed via AWS ALB Ingress**
- Domain: your-domain.com

### Service Discovery

Backends communicate using Kubernetes DNS:
- `http://auth-service:3001`
- `http://streaming-service:3002`
- etc.

## Monitoring & Logging

### CloudWatch Integration

Enable container insights in EKS:

```bash
eksctl utils associate-iam-oidc-provider --region $AWS_REGION --cluster=$EKS_CLUSTER_NAME --approve

eksctl create iamserviceaccount \
  --cluster=$EKS_CLUSTER_NAME \
  --region $AWS_REGION \
  --namespace=amazon-cloudwatch \
  --name=cloudwatch-agent \
  --attach-policy-arn=arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy \
  --approve
```

### Health Checks

All services have health check endpoints:
- authService: `GET /health`
- streamingService: `GET /health`
- chatService: Uses socket.io health
- adminService: Implicit through operations

## Scaling

### Horizontal Pod Autoscaler

```bash
kubectl autoscale deployment auth-deployment \
  --min=2 --max=5 \
  --cpu-percent=70 \
  -n streaming-app
```

## Database Initialization

### First Time Setup

```bash
# Apply initialization job
kubectl apply -f k8s/mongodb/init-job.yaml -n streaming-app

# Watch the job
kubectl logs -f job/mongodb-init -n streaming-app
```

## Backup Strategy

### For MongoDB Atlas
- Automatic daily backups
- Point-in-time recovery (24 hours)

### For Self-Hosted MongoDB
```bash
# Create backup
kubectl exec -it mongodb-0 -- \
  mongodump --uri="mongodb://root:password@localhost:27017" \
  --out=/backup

# Create scheduled backup job
kubectl apply -f k8s/mongodb/backup-cronjob.yaml
```

## Troubleshooting

### Check Pod Status
```bash
kubectl describe pod <pod-name> -n streaming-app
```

### View Logs
```bash
kubectl logs <pod-name> -n streaming-app
kubectl logs <pod-name> -n streaming-app --previous  # for crashed pods
```

### MongoDB Connection Issues
```bash
# Test MongoDB connection from pod
kubectl run -it --rm debug --image=mongo:latest --restart=Never -- \
  mongo mongodb://root:password@mongodb:27017/streamingapp
```

### Restart Deployment
```bash
kubectl rollout restart deployment/auth-deployment -n streaming-app
```

## Security Best Practices

1. **Use RBAC**: Define service accounts with minimal permissions
2. **Network Policies**: Restrict pod-to-pod communication
3. **Secrets Management**: Use AWS Secrets Manager integration (External Secrets Operator)
4. **Image Scanning**: Enable ECR image scanning for vulnerabilities
5. **Pod Security Policies**: Enforce pod security standards
6. **SSL/TLS**: Use cert-manager for automatic certificate management
7. **IAM Roles for Service Accounts (IRSA)**: Instead of embedding credentials

## Cost Optimization

1. Use appropriate node sizes (t3.medium for dev, c5.large for prod)
2. Enable cluster autoscaling
3. Use spot instances for non-critical workloads
4. Set resource limits and requests
5. Use multi-AZ for high availability (adds cost)

## Next Steps

1. Configure SSL/TLS with ACM and cert-manager
2. Set up monitoring with Prometheus + Grafana
3. Implement CI/CD pipeline (GitHub Actions → ECR → EKS)
4. Configure backup strategy
5. Plan disaster recovery

## Support & References

- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [MongoDB Atlas Docs](https://docs.atlas.mongodb.com/)
- [Helm Documentation](https://helm.sh/docs/)

