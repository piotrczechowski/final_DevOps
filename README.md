# Final DevOps Project: AWS Infrastructure with CI/CD and Monitoring

## Overview

This project deploys a complete DevOps infrastructure on AWS using Terraform, including VPC, EKS (Kubernetes), RDS (MySQL and Aurora), ECR, Jenkins for CI/CD, Argo CD for GitOps, Prometheus for monitoring, and Grafana for dashboards. A sample Django application is included with Helm charts for deployment.

The infrastructure supports a scalable, secure, and monitored environment for deploying containerized applications.

## Architecture

- **VPC**: Isolated network with public and private subnets across multiple availability zones.
- **EKS**: Managed Kubernetes cluster with node groups and EBS CSI driver.
- **RDS**: MySQL instance and Aurora cluster for database services.
- **ECR**: Container registry for storing Docker images.
- **Jenkins**: CI/CD server deployed via Helm for building and deploying applications.
- **Argo CD**: GitOps tool for continuous deployment, with custom charts for application management.
- **Prometheus & Grafana**: Monitoring stack for metrics collection and visualization.
- **Django App**: Sample application with Helm chart, including HPA for auto-scaling.

## Prerequisites

- AWS CLI configured with appropriate permissions (IAM user with admin access or specific policies for EC2, EKS, RDS, etc.).
- Terraform v1.0+ installed.
- kubectl installed and configured.
- Helm v3+ installed.
- Docker for building images.
- Git for version control.

## Project Structure

```
Project/
├── main.tf                  # Main file for connecting modules
├── backend.tf               # Backend setup for states (S3 + DynamoDB)
├── outputs.tf               # General conclusions about resources
├── variables.tf             # Input variables
├── modules/                 # Catalogue with all modules
│   ├── s3-backend/          # Module for S3 and DynamoDB
│   ├── vpc/                 # Module for VPC
│   ├── ecr/                 # Module for ECR
│   ├── eks/                 # Module for EKS
│   ├── rds/                 # Module for RDS
│   ├── jenkins/             # Module for Jenkins
│   ├── argo_cd/             # Module for Argo CD
│   └── monitoring/          # Module for Prometheus and Grafana
├── charts/
│   └── django-app/          # Helm chart for Django app
└── Django/                  # Django application source
    ├── app/                 # Django app code
    ├── Dockerfile           # Docker build file
    ├── Jenkinsfile          # Jenkins pipeline
    ├── docker-compose.yaml  # Local development
    └── requirements.txt     # Python dependencies
```

## Deployment Steps

### 1. Environment Preparation

- Clone or navigate to the project directory.
- Review and update `variables.tf` for your environment (e.g., region, CIDR blocks).
- Ensure AWS credentials are set.

### 2. Initialize Terraform

```bash
terraform init
```

This downloads providers and modules.

### 3. Plan the Deployment

```bash
terraform plan
```

Review the plan to ensure resources are created as expected.

### 4. Apply the Infrastructure

```bash
terraform apply
```

Confirm with `yes` to deploy. This may take 20-30 minutes.

**Note on Backend**: The backend is configured for S3. If deploying for the first time:

- Comment out the `backend` block in `backend.tf`.
- Run `terraform init` and `terraform apply` to create S3 and DynamoDB.
- Uncomment the backend block, update with actual bucket/table names from outputs.
- Run `terraform init` again to migrate state.

### 5. Configure kubectl

After EKS is created, update kubeconfig:

```bash
aws eks update-kubeconfig --name $(terraform output eks_cluster_name)
```

### 6. Verify Resources

Check namespaces:

```bash
kubectl get all -n jenkins
kubectl get all -n argocd
kubectl get all -n monitoring
```

### 7. Access Services

- **Jenkins**: `kubectl port-forward svc/jenkins 8080:8080 -n jenkins` → Access at http://localhost:8080 (admin/admin)
- **Argo CD**: `kubectl port-forward svc/argocd-server 8081:443 -n argocd` → Access at https://localhost:8081 (admin/admin)
- **Grafana**: `kubectl port-forward svc/grafana 3000:80 -n monitoring` → Access at http://localhost:3000 (admin/admin)

## Application Deployment

### Build and Push Docker Image

```bash
cd Django
docker build -t <your-ecr-repo>/django-app:latest .
aws ecr get-login-password --region <region> | docker login --username AWS --password-stdin <your-ecr-repo>
docker push <your-ecr-repo>/django-app:latest
```

### Deploy via Argo CD

- Update `charts/django-app/values.yaml` with the ECR repo URL and RDS endpoint.
- In Argo CD UI, create an application pointing to this repo's `charts/django-app` path.
- Sync to deploy.

### Local Development

```bash
cd Django
docker-compose up
```

## Monitoring and Metrics

- Access Grafana at the forwarded port.
- Default dashboards include Kubernetes metrics.
- Prometheus scrapes metrics from the cluster.

## Security Considerations

- VPC with private subnets for databases.
- Security groups restrict access.
- IAM roles with minimal permissions.
- Secrets management: Use AWS Secrets Manager for DB credentials in production.

## Auto-scaling

- EKS node groups can scale.
- HPA configured for Django app based on CPU utilization.

## Cleanup

To avoid unexpected costs, destroy resources after review:

```bash
terraform destroy
```

**Warning**: This deletes the S3 bucket and DynamoDB table. Reinitialize if redeploying.

## Grading Criteria

- **Environment (20 points)**: Correct AWS architecture.
- **Security (20 points)**: VPC, IAM, Security Groups.
- **Application Deployment (30 points)**: CI/CD with Jenkins/Argo CD.
- **Monitoring/Auto-scaling (20 points)**: Prometheus, Grafana, HPA.
- **Documentation (10 points)**: Clear, structured README.

Ensure all components are functional and documented.

## Troubleshooting

- If `terraform apply` fails, check AWS limits and permissions.
- For EKS issues, verify IAM roles and subnets.
- Helm releases may need retries if dependencies fail.

## Contributing

- Update Terraform code as needed.
- Test locally before deploying.
- Follow AWS best practices for cost optimization.
