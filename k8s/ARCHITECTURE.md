# EKS Architecture Documentation

## Overview

This document describes the architecture of the Streaming App deployed on AWS EKS with MongoDB.

## System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         Internet / DNS                           │
│                    (Route53 / External DNS)                      │
└────────────────────────────┬──────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                   AWS Elastic Load Balancer (ALB)               │
│              (Public IP / your-domain.com)                       │
└────────────────────────────┬──────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                  AWS VPC (172.31.0.0/16)                        │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │             EKS Cluster (streaming-app-cluster)             │ │
│  │                                                              │ │
│  │  ┌──────────────────────────────────────────────────────┐  │ │
│  │  │       Kubernetes Namespace: streaming-app             │  │ │
│  │  │                                                        │  │ │
│  │  │  ┌────────────────────────────────────────────────┐   │  │ │
│  │  │  │              Frontend Service                 │   │  │ │
│  │  │  │  ┌─────────────────────────────────────────┐   │   │  │ │
│  │  │  │  │  Frontend Pod (nginx)                   │   │   │  │ │
│  │  │  │  │  - React Application                    │   │   │  │ │
│  │  │  │  │  - Port 80                              │   │   │  │ │
│  │  │  │  └─────────────────────────────────────────┘   │   │  │ │
│  │  │  └────────────────────────────────────────────────┘   │  │ │
│  │  │                                                        │  │ │
│  │  │  ┌────────────────────────────────────────────────┐   │  │ │
│  │  │  │          Auth Service (authService)           │   │  │ │
│  │  │  │  ┌─────────────────────────────────────────┐   │   │  │ │
│  │  │  │  │  Auth Pod (Node.js)                     │   │   │  │ │
│  │  │  │  │  - JWT Token Management                 │   │   │  │ │
│  │  │  │  │  - User Authentication                  │   │   │  │ │
│  │  │  │  │  - Port 3001                            │   │   │  │ │
│  │  │  │  │  - Replicas: 2+                         │   │   │  │ │
│  │  │  │  └─────────────────────────────────────────┘   │   │  │ │
│  │  │  └────────────────────────────────────────────────┘   │  │ │
│  │  │                                                        │  │ │
│  │  │  ┌────────────────────────────────────────────────┐   │  │ │
│  │  │  │     Streaming Service (streamingService)      │   │  │ │
│  │  │  │  ┌─────────────────────────────────────────┐   │   │  │ │
│  │  │  │  │  Streaming Pod (Node.js)                │   │   │  │ │
│  │  │  │  │  - Video Streaming Logic                │   │   │  │ │
│  │  │  │  │  - S3 Integration                       │   │   │  │ │
│  │  │  │  │  - Port 3002                            │   │   │  │ │
│  │  │  │  │  - Replicas: 2+                         │   │   │  │ │
│  │  │  │  └─────────────────────────────────────────┘   │   │  │ │
│  │  │  └────────────────────────────────────────────────┘   │  │ │
│  │  │                                                        │  │ │
│  │  │  ┌────────────────────────────────────────────────┐   │  │ │
│  │  │  │        Admin Service (adminService)           │   │  │ │
│  │  │  │  ┌─────────────────────────────────────────┐   │   │  │ │
│  │  │  │  │  Admin Pod (Node.js)                    │   │   │  │ │
│  │  │  │  │  - Video Management                     │   │   │  │ │
│  │  │  │  │  - Content Upload                       │   │   │  │ │
│  │  │  │  │  - Port 3003                            │   │   │  │ │
│  │  │  │  │  - Replicas: 2+                         │   │   │  │ │
│  │  │  │  └─────────────────────────────────────────┘   │   │  │ │
│  │  │  └────────────────────────────────────────────────┘   │  │ │
│  │  │                                                        │  │ │
│  │  │  ┌────────────────────────────────────────────────┐   │  │ │
│  │  │  │          Chat Service (chatService)           │   │  │ │
│  │  │  │  ┌─────────────────────────────────────────┐   │   │  │ │
│  │  │  │  │  Chat Pod (Node.js + socket.io)        │   │   │  │ │
│  │  │  │  │  - Real-time Messaging                  │   │   │  │ │
│  │  │  │  │  - WebSocket Support                    │   │   │  │ │
│  │  │  │  │  - Port 3004                            │   │   │  │ │
│  │  │  │  │  - Replicas: 2+                         │   │   │  │ │
│  │  │  │  └─────────────────────────────────────────┘   │   │  │ │
│  │  │  └────────────────────────────────────────────────┘   │  │ │
│  │  │                                                        │  │ │
│  │  │  ┌────────────────────────────────────────────────┐   │  │ │
│  │  │  │         MongoDB StatefulSet                    │   │  │ │
│  │  │  │  ┌─────────────────────────────────────────┐   │   │  │ │
│  │  │  │  │  MongoDB Pod (Replica Set)              │   │   │  │ │
│  │  │  │  │  - Port 27017                           │   │   │  │ │
│  │  │  │  │  - Persistent Volume (EBS - 20Gi)       │   │   │  │ │
│  │  │  │  │  - Replicas: 1-3                        │   │   │  │ │
│  │  │  │  └─────────────────────────────────────────┘   │   │  │ │
│  │  │  └────────────────────────────────────────────────┘   │  │ │
│  │  │                                                        │  │ │
│  │  └────────────────────────────────────────────────────────┘  │ │
│  │                                                              │ │
│  └────────────────────────────────────────────────────────────┘ │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │           System Pods (kube-system namespace)               │ │
│  │   - CoreDNS (Service Discovery)                             │ │
│  │   - AWS Load Balancer Controller                            │ │
│  │   - EBS CSI Driver                                          │ │
│  │   - Metrics Server (HPA support)                            │ │
│  └────────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────┘
         │                    │                      │
         ▼                    ▼                      ▼
    ┌─────────────┐   ┌──────────────┐   ┌────────────────┐
    │  AWS S3     │   │  AWS RDS or  │   │  CloudWatch    │
    │  (Videos)   │   │ MongoDB      │   │  (Monitoring)  │
    │             │   │ (Optional)   │   │                │
    └─────────────┘   └──────────────┘   └────────────────┘
```

## Components

### 1. Frontend (React Application)
- **Container**: nginx:1.27-alpine
- **Service Type**: ClusterIP
- **Port**: 80 (HTTP)
- **Replicas**: 2+
- **Features**:
  - Static SPA served by nginx
  - Environment variables for API URLs
  - Health checks: HTTP GET /

### 2. Auth Service
- **Container**: Node.js (custom image from backend/authService)
- **Service Type**: ClusterIP
- **Port**: 3001
- **Replicas**: 2+
- **Features**:
  - User registration and login
  - JWT token generation and validation
  - Password hashing with bcrypt
  - Email verification (nodemailer)
  - Database: MongoDB

### 3. Streaming Service
- **Container**: Node.js (custom image from backend/streamingService)
- **Service Type**: ClusterIP
- **Port**: 3002
- **Replicas**: 2+
- **Features**:
  - Video streaming logic
  - AWS S3 integration for video storage
  - Video metadata management
  - Database: MongoDB
  - Health endpoint: GET /health

### 4. Admin Service
- **Container**: Node.js (custom image from backend/adminService)
- **Service Type**: ClusterIP
- **Port**: 3003
- **Replicas**: 2+
- **Features**:
  - Video management and upload
  - Admin authentication
  - AWS S3 integration
  - Database: MongoDB

### 5. Chat Service
- **Container**: Node.js + socket.io (custom image from backend/chatService)
- **Service Type**: ClusterIP
- **Port**: 3004
- **Replicas**: 2+
- **Features**:
  - Real-time messaging with WebSocket
  - Socket.io for live communication
  - Message persistence in MongoDB
  - Support for sticky sessions (pod affinity or Redis)

### 6. MongoDB
- **Type**: StatefulSet or MongoDB Atlas
- **Port**: 27017
- **Storage**:
  - Type: EBS (gp2 or gp3)
  - Size: 20Gi (configurable)
  - ReclaimPolicy: Retain (data not deleted on PVC delete)
- **Persistence**: EBS volumes mounted at /data/db
- **Replica Set**: Optional (for HA)
- **Authentication**: Enabled with root user

## Networking

### Service-to-Service Communication
```
Frontend → Auth Service (http://auth-service:3001)
Frontend → Streaming Service (http://streaming-service:3002)
Frontend → Admin Service (http://admin-service:3003)
Frontend → Chat Service (ws://chat-service:3004)

All Services → MongoDB (mongodb://mongoroot:password@mongodb:27017)
```

### External Communication
```
Client → ALB (AWS Load Balancer)
  ↓
ALB → Ingress Controller
  ↓
Ingress Routes:
  - / → Frontend Service:80
  - /auth/* → Auth Service:3001
  - /streaming/* → Streaming Service:3002
  - /admin/* → Admin Service:3003
  - /chat/* → Chat Service:3004
```

### DNS Resolution
- **Service Discovery**: CoreDNS
- **Pod DNS**: `<pod-name>.<service-name>.<namespace>.svc.cluster.local`
- **Service DNS**: `<service-name>.<namespace>.svc.cluster.local`

## Storage

### Persistent Volumes
1. **MongoDB Data Volume**
   - Storage Class: `ebs-sc` (EBS gp2)
   - Size: 20Gi
   - Mount Path: `/data/db`
   - Claim: `mongodb-pvc`

2. **Backup Volume** (optional)
   - Storage Class: `ebs-sc`
   - Size: 50Gi
   - Mount Path: `/backup`
   - Used for scheduled backups

### Storage Classes
- `ebs-sc`: General Purpose (gp2) - Cost-effective
- `ebs-sc-gp3`: General Purpose (gp3) - Faster, slightly more expensive

## Configuration Management

### ConfigMap (Non-Sensitive)
- Stored in `streaming-app-config`
- Contains: API URLs, ports, bucket names, regions
- Updated via `k8s/configmap.yaml`

### Secrets (Sensitive)
- Stored in `streaming-app-secrets` and `mongodb-secret`
- Contains: JWT_SECRET, AWS credentials, MongoDB credentials
- Base64 encoded at rest
- Can be encrypted with AWS KMS

## Security Architecture

### Authentication & Authorization
1. **JWT Authentication**
   - Auth Service issues JWT tokens
   - Other services validate tokens
   - Tokens include: user ID, roles, expiration

2. **RBAC (Role-Based Access Control)**
   - ServiceAccount per service
   - Role defined with minimal permissions
   - RoleBinding connects SA to Role

3. **Network Security**
   - Services use ClusterIP (internal only)
   - Ingress exposes only Frontend + API endpoints
   - Network policies can restrict pod-to-pod communication

### Pod Security
- Containers run as non-root user
- Read-only root filesystem (where possible)
- Security capabilities dropped (all capabilities dropped, added back as needed)
- Resource limits prevent resource exhaustion attacks

### Secrets Management
- Secrets stored encrypted in etcd
- IAM roles for service accounts (IRSA) for AWS credentials
- No credentials in Docker images
- Rotation strategy: Update secret → Restart pods

## Scaling Strategy

### Horizontal Pod Autoscaling (HPA)
```yaml
Min Replicas: 2 (HA requirement)
Max Replicas: 5
Target CPU: 70%
Target Memory: 80% (if using memory metrics)
```

### Vertical Pod Autoscaling (optional)
- Recommends resource requests/limits
- Helps optimize resource allocation

### Cluster Autoscaling
- Min Nodes: 1
- Max Nodes: 4
- Automatically scales based on pending pods

## Resource Allocation

### Frontend
- **CPU Request**: 100m | **Limit**: 200m
- **Memory Request**: 128Mi | **Limit**: 256Mi
- **Reasoning**: Lightweight nginx serving static files

### Auth Service
- **CPU Request**: 250m | **Limit**: 500m
- **Memory Request**: 256Mi | **Limit**: 512Mi
- **Reasoning**: Authentication workload, database queries

### Streaming Service
- **CPU Request**: 500m | **Limit**: 1000m
- **Memory Request**: 512Mi | **Limit**: 1Gi
- **Reasoning**: Video streaming, S3 operations, larger payloads

### Admin Service
- **CPU Request**: 250m | **Limit**: 500m
- **Memory Request**: 256Mi | **Limit**: 512Mi
- **Reasoning**: Video management, admin operations

### Chat Service
- **CPU Request**: 250m | **Limit**: 500m
- **Memory Request**: 256Mi | **Limit**: 512Mi
- **Reasoning**: WebSocket connections, real-time messaging

### MongoDB
- **CPU Request**: 500m | **Limit**: 1000m
- **Memory Request**: 512Mi | **Limit**: 2Gi
- **Reasoning**: Database workload, indexing

**Total for 2 replicas each + MongoDB**: ~4.5 CPU cores, ~8Gi RAM

## High Availability

### Pod Level
- Multiple replicas per service (2+)
- Rolling updates (no downtime)
- Pod anti-affinity (spread across nodes)

### Node Level
- Multi-AZ node groups (if available)
- Auto-recovery from node failures
- Cluster autoscaling

### Database Level
- Persistent volumes (EBS)
- Backup strategy (daily backups)
- MongoDB replica sets (optional)
- MongoDB Atlas automatic failover

## Monitoring & Logging

### Metrics
- **Source**: Prometheus (optional) or CloudWatch
- **Metrics**: CPU, Memory, Network, Pod count, Request rate
- **Dashboards**: CloudWatch or Grafana

### Logs
- **Source**: Pod logs aggregated to CloudWatch
- **Log Groups**: `/aws/eks/streaming-app-*`
- **Retention**: 30 days (configurable)

### Alerts
- High memory usage
- Pod crash loops
- Service unavailability
- Database connection failures

## Disaster Recovery

### Backup Strategy
1. **MongoDB Data**
   - CronJob runs daily at 2 AM UTC
   - Creates mongodump to EBS volume
   - Keeps 7 days of backups
   - Can also use MongoDB Atlas automated backups

2. **Application Configuration**
   - Stored in Git (k8s manifests)
   - Version controlled
   - Can recreate entire cluster from git

3. **Secrets**
   - Stored in AWS Secrets Manager (recommended)
   - Encrypted with KMS
   - Access logged and audited

### Recovery Procedures
1. **Pod Failure**: Auto-recovery by Kubernetes
2. **Node Failure**: Pod rescheduled to other nodes
3. **Cluster Failure**: 
   - Recreate cluster from terraform/eksctl config
   - Restore MongoDB from backup
   - Reapply k8s manifests
4. **Data Loss**:
   - Restore MongoDB from backup
   - Expected RTO: 30-60 minutes

## Deployment Pipeline

### Automated Deployment (CI/CD)
1. Developer pushes code to GitHub
2. GitHub Actions triggered
3. Build Docker images
4. Push to ECR
5. Update manifests with new image tags
6. Deploy to EKS (dev → staging → prod)
7. Run smoke tests
8. Notify team

### Manual Deployment
1. Build images locally
2. Push to ECR
3. Update manifest image tags
4. Apply manifests: `kubectl apply -f k8s/`
5. Monitor rollout: `kubectl rollout status`

## Cost Analysis

### Typical Monthly Costs (3-month estimate)
- **EKS Cluster**: $73/month
- **EC2 Nodes** (2 t3.medium): ~$40/month
- **EBS Volumes** (MongoDB + backups): ~$5/month
- **Data Transfer**: ~$5/month
- **S3 Storage**: Variable
- **CloudWatch Logs**: ~$5/month
- **Total**: ~$130/month (without S3 or data transfer)

### Cost Optimization Tips
1. Use auto-scaling (reduce underutilized capacity)
2. Use spot instances (up to 70% discount)
3. Reserved instances (for baseline capacity)
4. Monitor and remove unused resources
5. Use MongoDB Atlas free tier for dev/test

## Security Compliance

### Built-in Controls
- Kubernetes RBAC
- Network policies
- Pod security policies
- Secrets encryption (at rest)
- TLS for all communications (in transit)
- Audit logging (EKS audit logs)

### Additional Recommendations
- Enable AWS KMS encryption for secrets
- Implement image scanning in ECR
- Regular security updates and patching
- Implement OPA/Gatekeeper policies
- Regular penetration testing
- Compliance monitoring (AWS Config)

## Maintenance

### Regular Tasks
- **Daily**: Monitor logs and metrics
- **Weekly**: Review resource usage, check for errors
- **Monthly**: Update dependencies, test disaster recovery
- **Quarterly**: Security audit, cost review, capacity planning

### Update Procedures
1. Test updates in dev environment
2. Schedule maintenance window
3. Update in staging (blue-green deployment)
4. Update in production (rolling update)
5. Monitor for issues
6. Rollback if needed

## Summary

This architecture provides:
- ✅ **Scalability**: HPA + cluster autoscaling
- ✅ **High Availability**: Multiple replicas, multi-AZ
- ✅ **Security**: RBAC, network policies, encrypted secrets
- ✅ **Monitoring**: CloudWatch integration
- ✅ **Disaster Recovery**: Automated backups, reproducible infrastructure
- ✅ **Cost Efficiency**: Auto-scaling, resource optimization

