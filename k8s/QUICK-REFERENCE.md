# EKS Deployment - Quick Reference Guide

## Environment Variables Setup

```bash
# Set these in your shell profile or before running scripts
export AWS_REGION=us-east-1
export AWS_ACCOUNT_ID=123456789012  # Your AWS Account ID
export EKS_CLUSTER_NAME=streaming-app-cluster
export ECR_REGISTRY=$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com
export NAMESPACE=streaming-app
```

## Installation Order

### 1. Prerequisites
```bash
# Install required tools
# macOS with Homebrew
brew install awscli@2 kubectl helm eksctl docker

# Windows with Chocolatey
choco install awscli kubectl helm eksctl docker-desktop

# Verify installations
aws --version
kubectl version --client
helm version
eksctl version
```

### 2. AWS Configuration
```bash
# Configure AWS credentials
aws configure

# Test connection
aws sts get-caller-identity
```

### 3. Create EKS Cluster
```bash
# Make script executable (Linux/macOS)
chmod +x ./scripts/setup-eks.sh

# Run setup script
./scripts/setup-eks.sh
```

### 4. Update Manifests
Edit the following files with your values:

**k8s/configmap.yaml:**
- `AWS_S3_BUCKET`: Your S3 bucket name
- `REACT_APP_*`: Your domain URLs

**k8s/secrets.yaml:**
- `JWT_SECRET`: Generate with `openssl rand -base64 32`
- `MONGO_URI`: Your MongoDB connection string
- `AWS_ACCESS_KEY_ID`: Your AWS credentials
- `AWS_SECRET_ACCESS_KEY`: Your AWS credentials
- `MONGO_INITDB_ROOT_PASSWORD`: Your MongoDB password

**k8s/auth-deployment.yaml** and other deployments:
- `YOUR_ECR_REGISTRY`: Replace with your actual ECR registry URL

### 5. Build and Push Images
```bash
# Make script executable
chmod +x ./scripts/build-and-push.sh

# Run build and push
./scripts/build-and-push.sh
```

### 6. Deploy Application
```bash
# Make script executable
chmod +x ./scripts/deploy.sh

# Run deployment
./scripts/deploy.sh
```

## Common Commands

### Cluster Management
```bash
# Get cluster info
kubectl cluster-info
kubectl get nodes
kubectl get namespaces

# Update kubeconfig
aws eks update-kubeconfig --name $EKS_CLUSTER_NAME --region $AWS_REGION
```

### Namespace Operations
```bash
# List resources in namespace
kubectl get all -n streaming-app

# Describe namespace
kubectl describe namespace streaming-app

# Delete namespace (WARNING: deletes all resources)
kubectl delete namespace streaming-app
```

### Pod Operations
```bash
# List pods
kubectl get pods -n streaming-app
kubectl get pods -n streaming-app -w  # Watch

# Get pod details
kubectl describe pod <pod-name> -n streaming-app

# View pod logs
kubectl logs <pod-name> -n streaming-app
kubectl logs -f <pod-name> -n streaming-app  # Follow logs
kubectl logs <pod-name> -n streaming-app --previous  # Previous container logs

# Execute command in pod
kubectl exec -it <pod-name> -n streaming-app -- /bin/bash

# Port forward
kubectl port-forward <pod-name> 8080:3001 -n streaming-app
```

### Deployment Operations
```bash
# List deployments
kubectl get deployments -n streaming-app

# Describe deployment
kubectl describe deployment auth-deployment -n streaming-app

# Scale deployment
kubectl scale deployment auth-deployment --replicas=3 -n streaming-app

# Restart deployment
kubectl rollout restart deployment/auth-deployment -n streaming-app

# Check rollout status
kubectl rollout status deployment/auth-deployment -n streaming-app

# View rollout history
kubectl rollout history deployment/auth-deployment -n streaming-app

# Rollback to previous version
kubectl rollout undo deployment/auth-deployment -n streaming-app

# Rollback to specific revision
kubectl rollout undo deployment/auth-deployment --to-revision=2 -n streaming-app
```

### Service & Ingress
```bash
# List services
kubectl get svc -n streaming-app

# Describe service
kubectl describe svc auth-service -n streaming-app

# List ingress
kubectl get ingress -n streaming-app

# Describe ingress
kubectl describe ingress streaming-app-ingress -n streaming-app
```

### Secrets & ConfigMap
```bash
# List secrets
kubectl get secrets -n streaming-app

# Decode secret (base64)
kubectl get secret streaming-app-secrets -n streaming-app -o jsonpath='{.data.JWT_SECRET}' | base64 -d

# Update secret
kubectl delete secret streaming-app-secrets -n streaming-app
kubectl apply -f k8s/secrets.yaml -n streaming-app

# List ConfigMaps
kubectl get configmap -n streaming-app

# View ConfigMap
kubectl get configmap streaming-app-config -n streaming-app -o yaml
```

### Debugging
```bash
# Get events
kubectl get events -n streaming-app --sort-by='.lastTimestamp'

# Describe pod for events
kubectl describe pod <pod-name> -n streaming-app

# Check resource usage
kubectl top nodes
kubectl top pods -n streaming-app

# Check storage
kubectl get pvc -n streaming-app
kubectl get pv

# Check MongoDB status
kubectl exec -it mongodb-0 -n streaming-app -- mongo -u mongoroot -p $MONGO_PASSWORD --eval "rs.status()"
```

### Database Operations
```bash
# Connect to MongoDB from pod
kubectl exec -it mongodb-0 -n streaming-app -- mongo -u mongoroot -p <password>

# MongoDB commands
# Inside mongo shell:
> show dbs
> use streamingapp
> show collections
> db.users.find()
> db.videos.find().limit(1)

# Backup MongoDB
kubectl exec mongodb-0 -n streaming-app -- \
  mongodump -u mongoroot -p <password> --out=/backup

# Restore MongoDB
kubectl exec mongodb-0 -n streaming-app -- \
  mongorestore -u mongoroot -p <password> /backup
```

### Status Checks
```bash
# Check all resources status
kubectl get all -n streaming-app

# Get detailed status
kubectl get all -n streaming-app -o wide

# Check pod status details
kubectl describe pods -n streaming-app | grep -A 5 "Status:"

# Check for failed containers
kubectl get pods -n streaming-app | grep -i error

# Check resource requests/limits
kubectl describe nodes

# Check persistent volumes
kubectl get pv
kubectl describe pv <pv-name>
```

## Key Endpoints

After deployment:
- **Frontend**: `https://your-domain.com`
- **Auth Service**: `https://your-domain.com/auth`
- **Streaming Service**: `https://your-domain.com/streaming`
- **Admin Service**: `https://your-domain.com/admin`
- **Chat Service**: `https://your-domain.com/chat` (WebSocket)

## Monitoring

### CloudWatch
```bash
# View logs in CloudWatch
aws logs tail /aws/eks/streaming-app --follow

# Get pod logs from CloudWatch
aws logs get-log-events \
  --log-group-name /aws/eks/streaming-app \
  --log-stream-name <stream-name>
```

### Prometheus (if installed)
```bash
# Port forward to Prometheus
kubectl port-forward -n prometheus svc/prometheus 9090:9090

# Access at http://localhost:9090
```

### Grafana (if installed)
```bash
# Port forward to Grafana
kubectl port-forward -n monitoring svc/grafana 3000:80

# Access at http://localhost:3000
```

## Cleanup

### Remove Deployment
```bash
# Delete namespace (removes all resources in it)
kubectl delete namespace streaming-app

# Delete specific resource
kubectl delete deployment auth-deployment -n streaming-app
kubectl delete svc auth-service -n streaming-app
```

### Delete EKS Cluster
```bash
# Delete cluster
eksctl delete cluster --name $EKS_CLUSTER_NAME --region $AWS_REGION

# Or via AWS Console
```

### Delete ECR Repositories
```bash
# Delete repository (must be empty or use --force)
aws ecr delete-repository \
  --repository-name authservice \
  --region $AWS_REGION \
  --force
```

## Useful Kubectl Plugins

```bash
# Install krew (package manager for kubectl plugins)
curl https://github.com/kubernetes-sigs/krew/releases/latest/download/krew-linux_amd64.tar.gz -o /tmp/krew.tar.gz
tar zxvf /tmp/krew.tar.gz -C /tmp/
/tmp/krew-linux_amd64 install krew

# Install useful plugins
kubectl krew install tail       # kubectl tail for logs
kubectl krew install ctx        # kubectl ctx for context switching
kubectl krew install ns         # kubectl ns for namespace switching
```

## Performance Tuning

### Enable Horizontal Pod Autoscaler
```bash
kubectl autoscale deployment auth-deployment \
  --min=2 --max=5 \
  --cpu-percent=70 \
  -n streaming-app
```

### Check HPA Status
```bash
kubectl get hpa -n streaming-app
kubectl describe hpa <hpa-name> -n streaming-app
```

### Adjust Resource Limits
Edit deployment and change:
```yaml
resources:
  requests:
    memory: "512Mi"    # Increase if pods are evicted
    cpu: "500m"
  limits:
    memory: "1Gi"      # Hard limit
    cpu: "1000m"
```

Then restart deployment:
```bash
kubectl rollout restart deployment/auth-deployment -n streaming-app
```

## Cost Monitoring

```bash
# View EC2 costs
aws ce get-cost-and-usage \
  --time-period Start=2024-01-01,End=2024-01-31 \
  --granularity MONTHLY \
  --metrics "BlendedCost" \
  --group-by Type=DIMENSION,Key=SERVICE

# Enable detailed monitoring in CloudWatch
aws monitoring put-metric-alarm \
  --alarm-name eks-cost-alert \
  --alarm-description "Alert if EKS costs exceed threshold"
```

## Getting Help

```bash
# Kubernetes help
kubectl --help
kubectl <command> --help

# Check API resources
kubectl api-resources

# Explain resource
kubectl explain deployment

# Validate manifest
kubectl apply -f <manifest> --dry-run=client

# Get detailed API docs
kubectl api-versions
```

