# Kubernetes Deployment with Terraform and Helm

**GoIT DevOps | Lesson 7**

Author: Oleg Sovetovs

## Overview

This project deploys a containerized Django application to Amazon
Elastic Kubernetes Service (EKS) using Terraform, Docker and Helm.

It extends the infrastructure provisioned in Lesson 5 and reuses
the Django application developed in Lesson 4.

The deployment includes a private container registry, automated
database migrations, Kubernetes health probes, external application
access and CPU-based horizontal pod autoscaling.

## Architecture

```mermaid
flowchart TD
    User[Client] --> LB[AWS Load Balancer]
    LB --> Service[Kubernetes Service]
    Service --> App[Django Deployment]
    App --> Pods[2 to 6 Django Pods]
    Pods --> DB[PostgreSQL]
    Metrics[Metrics Server] --> HPA[Horizontal Pod Autoscaler]
    HPA --> App
    Config[ConfigMap] --> Pods
    Secrets[Kubernetes Secrets] --> Pods
    ECR[Amazon ECR] --> App
```

## Infrastructure

| Component | Configuration |
|---|---|
| AWS Region | us-east-2 |
| Kubernetes | 1.37 |
| Terraform | 1.14.8 |
| AWS provider | 6.75.0 |
| Helm | 4.3.3 |
| kubectl | 1.37.4 |
| Worker nodes | 2 x t3.small |
| Node AMI | Amazon Linux 2023 |
| VPC | 10.0.0.0/16 |
| Public subnets | 3 |
| Private subnets | 3 |
| Container registry | Amazon ECR |
| Application | Django 6.1.4 |
| Application server | Gunicorn |
| Database | PostgreSQL 17 |
| Autoscaling | 2–6 replicas |
| CPU target | 70% |

## Repository structure

```text
.
├── main.tf
├── backend.tf
├── outputs.tf
├── .terraform.lock.hcl
├── .gitignore
├── README.md
├── modules/
│   ├── s3-backend/
│   ├── vpc/
│   ├── ecr/
│   └── eks/
│       ├── eks.tf
│       ├── variables.tf
│       └── outputs.tf
├── charts/
│   └── django-app/
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
│           ├── deployment.yaml
│           ├── service.yaml
│           ├── configmap.yaml
│           ├── hpa.yaml
│           ├── postgres.yaml
│           ├── migration.yaml
│           └── ingress.yaml
└── Django/
    ├── config/
    ├── Dockerfile
    ├── docker-compose.yml
    ├── manage.py
    ├── nginx/
    └── requirements.txt
```

## Terraform modules

### S3 Backend

Provides centralized Terraform state storage.

- S3 bucket versioning
- AES256 encryption
- Public access blocking
- DynamoDB state locking

DynamoDB locking is retained for compatibility with the
course requirements.

### VPC

Reuses the Lesson 5 network architecture.

| Availability Zone | Public subnet | Private subnet |
|---|---|---|
| us-east-2a | 10.0.1.0/24 | 10.0.4.0/24 |
| us-east-2b | 10.0.2.0/24 | 10.0.5.0/24 |
| us-east-2c | 10.0.3.0/24 | 10.0.6.0/24 |

The public route table connects to an Internet Gateway.
Private worker nodes access external services through a shared
NAT Gateway.

### ECR

The private repository stores the Django Docker image.

- Repository name `lesson-5-ecr`
- Image tag `lesson-7-v1`
- Image scanning on push enabled
- AES256 encryption
- Repository access policy
- IAM-based image pull permissions

The image upload was verified through AWS CLI.
Vulnerability scan findings were unavailable during verification.

### EKS

The EKS module provisions:

- Kubernetes control plane
- Managed EC2 worker node group
- Cluster and worker node IAM roles
- Required IAM policy attachments
- Private worker networking
- Restricted public Kubernetes API access
- Metrics Server add-on

The EKS API endpoint permits public access from the configured
administrator IPv4 address using a /32 CIDR block.

## Helm chart

| Template | Purpose |
|---|---|
| deployment.yaml | Django application deployment |
| service.yaml | External LoadBalancer service |
| configmap.yaml | Application environment variables |
| hpa.yaml | Horizontal Pod Autoscaler |
| postgres.yaml | Internal PostgreSQL database |
| migration.yaml | Django database migrations |
| ingress.yaml | Optional Ingress and TLS |

### Configuration management

The Django Deployment consumes its ConfigMap through `envFrom`.

Non-sensitive configuration includes:

- DJANGO_DEBUG
- DJANGO_ALLOWED_HOSTS
- POSTGRES_DB
- POSTGRES_USER
- POSTGRES_HOST
- POSTGRES_PORT

Sensitive values are supplied through a Kubernetes Secret named
`django-secrets`.

- DJANGO_SECRET_KEY
- POSTGRES_PASSWORD

The Secret is created separately and excluded from Git.

### Resource allocation

| Resource | Request | Limit |
|---|---:|---:|
| Django CPU | 100m | 500m |
| Django memory | 128Mi | 384Mi |
| PostgreSQL CPU | 100m | 500m |
| PostgreSQL memory | 128Mi | 384Mi |

### Horizontal Pod Autoscaling

The HPA uses the Kubernetes autoscaling/v2 API and CPU metrics
provided by Metrics Server.

| Parameter | Value |
|---|---:|
| Minimum replicas | 2 |
| Maximum replicas | 6 |
| CPU utilization target | 70% |
| Scale-up stabilization | 0 seconds |
| Scale-down stabilization | 120 seconds |

CPU utilization is calculated relative to requested CPU resources.

### Health endpoints

| Endpoint | Purpose |
|---|---|
| `/` | Application dashboard |
| `/health/` | Application liveness |
| `/ready/` | PostgreSQL connectivity and readiness |

## Prerequisites

- Terraform
- AWS CLI v2
- Docker
- kubectl
- Helm
- Python 3
- AWS credentials with appropriate permissions
- Existing Lesson 5 Terraform backend for a continuing deployment

## Deployment instructions

### 1. Clone the repository

```bash
git clone --branch lesson-7 https://github.com/osovetovs/goit-devops.git
cd goit-devops
```

### 2. Configure AWS credentials

```bash
export AWS_PROFILE=your-profile
export AWS_REGION=us-east-2

aws sts get-caller-identity
```

Replace `your-profile` with an authenticated AWS CLI profile.

### 3. Configure administrator access

```bash
PUBLIC_IP=$(curl -4fsS https://checkip.amazonaws.com)

printf 'admin_cidr = "%s/32"\n' "$PUBLIC_IP" > terraform.tfvars
```

The variable file is excluded from version control.

### 4. Initialize Terraform

For an existing Lesson 5 backend in the same AWS account:

```bash
terraform init
terraform fmt -check -recursive
terraform validate
```

For a fresh deployment in another account, bootstrap the backend
before initializing remote state.

```bash
mv backend.tf backend.tf.disabled

terraform init

terraform plan -target=module.s3_backend -out=bootstrap.tfplan
terraform apply bootstrap.tfplan

BUCKET_NAME=$(terraform output -raw s3_bucket_name)

mv backend.tf.disabled backend.tf

sed -i -E \
  "s/^([[:space:]]*bucket[[:space:]]*=).*/\1 \"$BUCKET_NAME\"/" \
  backend.tf

terraform fmt
terraform init -migrate-state
```

Confirm state migration when prompted.

The Lesson 5 and Lesson 7 configurations share the same backend.
Avoid applying the older branch while Lesson 7 resources exist.

### 5. Deploy infrastructure

```bash
terraform plan -out=eks.tfplan
terraform apply eks.tfplan
terraform output
```

### 6. Configure Kubernetes access

```bash
aws eks update-kubeconfig \
  --region us-east-2 \
  --name goit-devops-eks

kubectl get nodes
kubectl get pods -n kube-system
kubectl top nodes
```

### 7. Build and upload the Docker image

```bash
ECR_URL=$(terraform output -raw ecr_repository_url)
REGISTRY="${ECR_URL%%/*}"

aws ecr get-login-password --region us-east-2 \
  | docker login --username AWS --password-stdin "$REGISTRY"

docker build --platform linux/amd64 \
  -t goit-django:lesson-7 ./Django

docker tag goit-django:lesson-7 "$ECR_URL:lesson-7-v1"

docker push "$ECR_URL:lesson-7-v1"

docker logout "$REGISTRY"
```

Ensure that the local user has Docker access or run Docker
commands with the required privileges.

Verify the image:

```bash
aws ecr describe-images \
  --repository-name lesson-5-ecr \
  --image-ids imageTag=lesson-7-v1
```

### 8. Create namespace and secrets

```bash
kubectl create namespace django \
  --dry-run=client -o yaml | kubectl apply -f -
```

Create the application credentials once.

```bash
python3 - <<'PY' | kubectl create -f -
import json
import secrets

print(json.dumps({
    "apiVersion": "v1",
    "kind": "Secret",
    "metadata": {
        "name": "django-secrets",
        "namespace": "django"
    },
    "type": "Opaque",
    "stringData": {
        "DJANGO_SECRET_KEY": secrets.token_urlsafe(64),
        "POSTGRES_PASSWORD": secrets.token_urlsafe(32)
    }
}))
PY
```

Preserve existing credentials during subsequent deployments.

### 9. Validate and deploy Helm chart

```bash
helm lint charts/django-app

helm template django-app charts/django-app \
  --namespace django

ECR_URL=$(terraform output -raw ecr_repository_url)

helm upgrade --install django-app charts/django-app \
  --namespace django \
  --set-string image.repository="$ECR_URL" \
  --wait \
  --wait-for-jobs \
  --timeout 12m
```

### 10. Verify application deployment

```bash
helm list -n django

kubectl get all -n django

kubectl get configmap django-app-config -n django

kubectl get hpa -n django

kubectl top pods -n django

kubectl exec -n django deployment/django-app -- \
  python manage.py migrate --check
```

Retrieve the AWS LoadBalancer hostname.

```bash
LB_HOST=$(kubectl get service django-app \
  -n django \
  -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

echo "http://$LB_HOST"

curl -fsS "http://$LB_HOST/health/"
curl -fsS "http://$LB_HOST/ready/"
```

## Autoscaling verification

The application was tested using an internal Kubernetes Job
with six concurrent HTTP workers for 120 seconds.

The test generated requests against the internal `/health/`
endpoint while monitoring HPA and pod utilization.

Run the following commands during load testing:

```bash
kubectl get hpa -n django --watch
kubectl top pods -n django
kubectl describe hpa django-app -n django
kubectl get deployment django-app -n django
```

### Recorded test results

| Metric | Result |
|---|---:|
| Successful HTTP requests | 30,083 |
| Failed HTTP requests | 0 |
| HTTP success rate | 100% |
| Initial ready replicas | 2 |
| Intermediate ready replicas | 4 |
| Maximum ready replicas | 6 |
| Peak CPU utilization relative to requests | 198% |
| Configured CPU threshold | 70% |

The HPA increased the deployment from two to four replicas
and subsequently from four to six replicas.

All six application replicas reached the Ready state.

CPU utilization decreased to approximately 1–2% after the
load test. The HPA entered its scale-down stabilization period.

The temporary load generator was deleted after testing.

## Deployment verification results

| Component | Result |
|---|---|
| Terraform validation | Passed |
| Terraform deployment | Passed |
| Infrastructure drift check | Passed |
| EKS cluster | ACTIVE |
| Worker nodes | 2 Ready |
| Metrics Server | ACTIVE |
| Docker image upload | Passed |
| Helm chart lint | Passed |
| ConfigMap injection | Passed |
| PostgreSQL connectivity | Passed |
| Database migrations | Completed |
| Public LoadBalancer | HTTP 200 |
| Application readiness | READY |
| Automatic scale-up | Verified |

## Optional Ingress and TLS

The Helm chart supports configurable Ingress and TLS.

```yaml
ingress:
  enabled: true
  className: nginx
  host: app.example.com
  path: /
  pathType: Prefix
  tls: true
  clusterIssuer: letsencrypt-prod
```

This requires a compatible Ingress controller, DNS configuration,
cert-manager and a configured ClusterIssuer.

Add the selected domain to DJANGO_ALLOWED_HOSTS.

Ingress and TLS templates were rendered and validated locally.
The optional domain-based deployment was not enabled.

## Security considerations

- Restricted Kubernetes API endpoint access.
- Private worker node networking.
- IAM-based access to ECR.
- Non-root Django container.
- Disabled privilege escalation for Django.
- Dropped Linux capabilities for Django.
- Kubernetes Secrets for sensitive configuration.
- Separate ConfigMap for non-sensitive settings.
- Encrypted and versioned Terraform state.
- Terraform credentials and local variable files excluded from Git.

## Limitations

PostgreSQL uses temporary emptyDir storage for this laboratory
deployment. Replacing its pod removes the database contents.

Persistent storage or an external managed database is required
for production use.

A single NAT Gateway is used to reduce laboratory expenses.

The public demonstration endpoint uses HTTP.
TLS requires the optional Ingress configuration.

## Cleanup

Remove application resources before deleting EKS so AWS can
release the external LoadBalancer.

```bash
helm uninstall django-app -n django --wait
kubectl get services -n django
kubectl delete namespace django
```

Verify that the external AWS LoadBalancer has been removed.

To remove the EKS deployment and billable NAT resources while
preserving the reusable Lesson 5 infrastructure:

```bash
terraform destroy \
  -target=module.eks \
  -target=module.vpc.aws_route_table_association.private \
  -target=module.vpc.aws_route_table.private \
  -target=module.vpc.aws_nat_gateway.main \
  -target=module.vpc.aws_eip.nat
```

Review the destruction plan before confirming.

A subsequent full Terraform apply recreates these resources.

For complete infrastructure removal, first migrate remote state
to local storage, back up the state, empty the ECR repository,
and remove all versions and delete markers from the dedicated
S3 state bucket after verifying the migration.

Then review and execute:

```bash
terraform destroy
```

Never delete the remote backend while it is still being used
to manage the active Terraform state.
