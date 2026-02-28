# Pre-Deployment Checklist

## AWS Account & IAM Setup
- [ ] AWS Account created
- [ ] IAM user created with appropriate permissions
- [ ] AWS CLI v2 installed and configured (`aws configure`)
- [ ] AWS credentials stored securely

## Tools Installation
- [ ] kubectl installed (v1.28 or later)
- [ ] Docker installed locally
- [ ] Helm 3.x installed
- [ ] eksctl installed
- [ ] AWS CLI v2 installed

## AWS Resources
- [ ] EKS cluster created (1.28+)
- [ ] EC2 node group configured (t3.medium or larger)
- [ ] VPC and subnets created
- [ ] Internet Gateway configured
- [ ] NAT Gateway configured (for private subnets)
- [ ] ECR repositories created (5 repositories):
  - [ ] authservice
  - [ ] streamingservice
  - [ ] adminservice
  - [ ] chatservice
  - [ ] frontend
- [ ] S3 bucket created for streaming content
- [ ] S3 bucket policy configured for app access
- [ ] IAM role for MongoDB Atlas access (if using Atlas)

## MongoDB Setup (Choose One)
### Option A: MongoDB Atlas
- [ ] MongoDB Atlas account created (https://www.mongodb.com/cloud/atlas)
- [ ] MongoDB cluster created
- [ ] Database user created
- [ ] Connection string obtained
- [ ] Network access configured (allow EKS node IPs or VPC peering)
- [ ] MONGO_URI secret configured

### Option B: Self-Hosted MongoDB
- [ ] Storage class configured for EBS volumes
- [ ] Persistent volumes created
- [ ] MongoDB backup storage configured
- [ ] MongoDB credentials set in secrets

## Application Configuration
- [ ] Dockerfiles reviewed and optimized (for security & efficiency)
- [ ] Environment variables identified and documented
- [ ] Secrets created (JWT_SECRET, AWS credentials, MongoDB credentials)
- [ ] ConfigMap updated with correct values
- [ ] Domain name registered (for frontend)
- [ ] SSL/TLS certificate configured (ACM or Let's Encrypt)

## Kubernetes Manifests
- [ ] Namespace manifest created
- [ ] Storage class manifest created
- [ ] Secrets manifest created and updated with actual values
- [ ] ConfigMap manifest created and updated
- [ ] MongoDB StatefulSet/Helm values updated
- [ ] All backend service deployments updated with correct ECR URIs
- [ ] Frontend deployment updated with correct ECR URI
- [ ] All services defined (ClusterIP)
- [ ] Ingress configured with correct domain
- [ ] Network policies configured (optional)
- [ ] RBAC policies configured

## Docker Images
- [ ] All Dockerfiles validated
- [ ] Multi-stage builds implemented (if not already done)
- [ ] Non-root users configured (for security)
- [ ] All Docker images built locally and tested
- [ ] Docker images tagged with version (e.g., v1.0.0, latest)
- [ ] All images pushed to ECR
- [ ] ECR image scanning enabled
- [ ] Image lifecycle policies configured (optional)

## EKS Cluster Prerequisites
- [ ] kubeconfig updated for cluster access
- [ ] AWS Load Balancer Controller installed
- [ ] EBS CSI driver installed (for persistent volumes)
- [ ] Metrics server installed (for HPA)
- [ ] CoreDNS configured

## Networking & Ingress
- [ ] Ingress controller installed (ALB or Nginx)
- [ ] ALB Ingress Controller IAM role created (if using ALB)
- [ ] Security groups configured for EKS
- [ ] Network ACLs configured
- [ ] Route 53 hosted zone created (optional)
- [ ] DNS records created pointing to ALB

## Monitoring & Logging
- [ ] CloudWatch Container Insights enabled
- [ ] CloudWatch log groups created
- [ ] CloudWatch alarms configured
- [ ] Prometheus/Grafana deployed (optional)
- [ ] Log aggregation configured (ELK stack or CloudWatch Logs)

## Security
- [ ] Pod security policies configured
- [ ] Network policies configured
- [ ] RBAC roles and bindings configured
- [ ] Service accounts created with minimal permissions
- [ ] Secrets encrypted at rest (AWS KMS)
- [ ] Image pull secrets configured (if using private registry)
- [ ] Pod security standards enforced

## Health Checks & Scaling
- [ ] Liveness probes configured for all services
- [ ] Readiness probes configured for all services
- [ ] Startup probes configured (if needed)
- [ ] Resource requests and limits configured
- [ ] Horizontal Pod Autoscaler (HPA) configured
- [ ] Cluster autoscaling configured

## Deployment
- [ ] All manifests applied to correct namespace
- [ ] MongoDB initialized (databases and indexes created)
- [ ] All pods running and healthy
- [ ] All services accessible
- [ ] Ingress configured and working
- [ ] Frontend accessible via domain
- [ ] API endpoints responding correctly
- [ ] WebSocket (chat) connection working

## Post-Deployment Verification
- [ ] Verify all pods are running: `kubectl get pods -n streaming-app`
- [ ] Verify services: `kubectl get svc -n streaming-app`
- [ ] Check logs for errors: `kubectl logs -f <pod-name> -n streaming-app`
- [ ] Test API endpoints
- [ ] Test authentication flow
- [ ] Test video streaming
- [ ] Test chat functionality
- [ ] Monitor resource usage
- [ ] Verify backups are working

## Backup & Disaster Recovery
- [ ] Backup strategy defined
- [ ] CronJob for MongoDB backups configured
- [ ] Backup retention policy set
- [ ] Backup storage tested
- [ ] Disaster recovery plan documented
- [ ] Restore procedures tested

## CI/CD Pipeline (Optional but Recommended)
- [ ] GitHub Actions workflow created
- [ ] Automated image builds configured
- [ ] Automated image push to ECR configured
- [ ] Automated deployment to EKS configured
- [ ] Deployment notifications configured

## Documentation
- [ ] Architecture diagram created
- [ ] Deployment runbook created
- [ ] Troubleshooting guide created
- [ ] Scaling procedures documented
- [ ] Disaster recovery procedures documented
- [ ] On-call procedures documented

## Cost Optimization
- [ ] Node type and count optimized
- [ ] Spot instances considered
- [ ] Cluster autoscaling configured
- [ ] Cost monitoring enabled
- [ ] Reserved capacity considered

---

## Phase Breakdown

### Phase 1: AWS Setup (Days 1-2)
- Create AWS account and IAM users
- Install tools (aws-cli, kubectl, helm, eksctl, docker)
- Create EKS cluster
- Create ECR repositories
- Create S3 bucket

### Phase 2: Prepare Application (Days 2-3)
- Review and optimize Dockerfiles
- Build Docker images locally
- Test images locally
- Push images to ECR
- Create Kubernetes manifests

### Phase 3: Configure MongoDB (Days 3-4)
- Choose MongoDB solution (Atlas vs Self-hosted)
- Set up MongoDB with credentials
- Create database and collections
- Test connection

### Phase 4: Deploy to EKS (Days 4-5)
- Configure secrets and ConfigMap
- Deploy MongoDB
- Deploy backend services
- Deploy frontend
- Configure ingress
- Test all endpoints

### Phase 5: Post-Deployment (Days 5-6)
- Configure monitoring and logging
- Set up backups
- Test disaster recovery
- Load testing
- Security audit

### Phase 6: Production Hardening (Days 6-7)
- Configure SSL/TLS
- Set up network policies
- Configure pod security
- Set up CI/CD pipeline
- Document runbooks

---

## Rollback Plan

If deployment fails:
1. `kubectl rollout undo deployment/<service-name> -n streaming-app`
2. Verify previous version is running
3. Check logs to identify issue
4. Fix and rebuild images
5. Re-deploy

## Support Resources

- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [MongoDB Documentation](https://docs.mongodb.com/)
- [AWS Load Balancer Controller](https://kubernetes-sigs.github.io/aws-load-balancer-controller/)
- [Helm Documentation](https://helm.sh/docs/)

