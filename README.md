# AWS DevOps Final Project

**Author:** Olegs Sovetovs

Automated deployment of a containerized Django application on Amazon EKS using Infrastructure as Code, continuous integration, GitOps and centralized monitoring.

## Architecture

| Layer | Technologies |
|---|---|
| Infrastructure | Terraform, AWS |
| Networking | VPC, NAT Gateway, Internet Gateway |
| Compute | EKS, EC2 managed node groups |
| Database | Amazon RDS PostgreSQL |
| Registry | Amazon ECR |
| Continuous Integration | Jenkins, Kaniko |
| Continuous Delivery | Argo CD, Helm |
| Monitoring | Prometheus, Grafana |
| Autoscaling | Kubernetes HPA |
| Security | IAM, Pod Identity, Secrets Manager |
| Terraform State | S3, DynamoDB |

## Repositories

- [Source code](https://github.com/osovetovs/goit-devops/tree/final-project)
- [GitOps configuration](https://github.com/osovetovs/goit-devops-gitops/tree/final-project)

## CI/CD Workflow

1. Developer pushes changes to the final-project branch.
2. Jenkins detects changes through SCM polling.
3. Jenkins provisions an ephemeral Kubernetes build agent.
4. Kaniko builds the Django container image.
5. The image is published to Amazon ECR.
6. Jenkins updates the image tag in the GitOps repository.
7. Argo CD detects the new revision.
8. Database migrations execute through synchronization hooks.
9. Kubernetes performs a rolling deployment.
10. Prometheus collects cluster metrics for Grafana dashboards.

## Project Structure

| Directory | Responsibility |
|---|---|
| modules/s3-backend | Encrypted remote Terraform state |
| modules/vpc | Networking and routing |
| modules/ecr | Container image registry |
| modules/eks | Kubernetes and managed workers |
| modules/rds | PostgreSQL, MySQL and Aurora support |
| modules/jenkins | Jenkins Helm deployment |
| modules/argo_cd | Argo CD and GitOps applications |
| modules/monitoring | Prometheus and Grafana |
| charts/django-app | Django Helm chart |
| Django/app | Application source code |
| Django/Jenkinsfile | CI pipeline |
| ci/jenkins-job.xml | Jenkins job configuration |

## Prerequisites

- AWS CLI v2
- Terraform 1.10+
- Kubernetes CLI
- Helm
- Git and GitHub CLI
- Python 3

The project extends the existing GoIT AWS environment in us-east-2.

Configure AWS authentication and administrator CIDR before deployment.
The existing S3 backend, GitHub deploy key and Kubernetes credentials are required.

## Terraform Deployment

    export AWS_PROFILE=goit-terraform
    export AWS_REGION=us-east-2

    terraform init
    terraform fmt -check -recursive
    terraform validate
    terraform plan -out=final.tfplan
    terraform apply final.tfplan

    aws eks update-kubeconfig --name goit-devops-eks --region us-east-2

For a fresh environment, bootstrap the S3 and DynamoDB backend first.
Provision networking and EKS before installing Kubernetes-dependent modules.

## Security

- Private worker and database subnets across three availability zones
- Restricted Kubernetes API access
- IAM roles and EKS Pod Identity
- Repository-scoped GitHub SSH deploy key
- Encrypted S3 state and EBS storage
- Encrypted PostgreSQL storage
- AWS Secrets Manager managed administrator credentials
- Dedicated PostgreSQL application account
- TLS database connections
- Internal Jenkins, Argo CD and Grafana services

## Database

The reusable Terraform module supports PostgreSQL, MySQL and Aurora.

The final environment uses PostgreSQL RDS with 20 GiB encrypted gp3 storage
and one-day automated backup retention.

Django connects through the django-final-db Kubernetes Secret.
The previous classroom PostgreSQL deployment remains separate.

## Kubernetes Verification

    kubectl get nodes
    kubectl get all -n jenkins
    kubectl get all -n argocd
    kubectl get all -n monitoring
    kubectl get all -n django

## Jenkins

    kubectl port-forward svc/jenkins 8080:8080 -n jenkins

Open http://localhost:8080

Select goit-final-django and inspect Build History and Console Output.
The pipeline uses Django/Jenkinsfile and polls Git every two minutes.

## Argo CD

    kubectl port-forward svc/argocd-server 8081:443 -n argocd
    kubectl get applications -n argocd

Open https://localhost:8081

Verify that django-app reports Healthy and Synced.
Automatic synchronization, pruning and self-healing are enabled.

## Prometheus and Grafana

    kubectl port-forward svc/grafana 3000:80 -n monitoring
    kubectl get pods -n monitoring

Open http://localhost:3000

Select Kubernetes dashboards to inspect CPU, memory, deployment availability
and pod resource consumption.

Prometheus collects metrics every 30 seconds.
Monitoring uses six-hour ephemeral retention for this demonstration.

## Horizontal Pod Autoscaling

| Parameter | Value |
|---|---|
| Minimum replicas | 2 |
| Maximum replicas | 6 |
| CPU utilization target | 70% |

    kubectl get hpa -n django
    kubectl top pods -n django
    kubectl top nodes

## Application Verification

    kubectl rollout status deployment/django-app -n django
    kubectl get svc django-app -n django

The application exposes health and readiness endpoints.

- /health/ — application liveness
- /ready/ — database availability

## Cleanup

Stop automated deployments before removing application resources.
Remove public load balancers and dependent Kubernetes workloads before EKS.

    terraform plan -destroy
    terraform destroy

Preserve the shared backend or migrate Terraform state locally before full destruction.
Verify retained snapshots, EBS volumes, Elastic IPs and NAT gateways.
