# Lesson 8–9 | Jenkins and Argo CD

Automated CI/CD for Django on Amazon EKS.

## Architecture

```mermaid
flowchart TD
    GitHub --> Jenkins
    Jenkins --> Kaniko
    Kaniko --> ECR
    Jenkins --> GitOps
    GitOps --> ArgoCD
    ArgoCD --> Helm
    Helm --> EKS
    ECR --> EKS
    EKS --> PostgreSQL
```

## Deployment

Requires AWS CLI, Terraform, kubectl, Helm and the existing lesson-7 backend.

```bash
terraform init
terraform validate
terraform plan
terraform apply
aws eks update-kubeconfig --name goit-devops-eks --region us-east-2
```

## Jenkins

```bash
kubectl port-forward svc/jenkins 8080:8080 -n jenkins
```

Open http://localhost:8080 and run goit-django-pipeline.
Check Console Output for SUCCESS.

Job configuration: jenkins/job.xml
Pipeline: Django/Jenkinsfile

Jenkins uses Kubernetes agents, Kaniko, AWS Pod Identity and the gitops-ssh Kubernetes Secret.

## Argo CD

```bash
kubectl port-forward svc/argocd-server 8081:443 -n argocd
kubectl get applications -n argocd
```

Open https://localhost:8081 and verify django-app is Synced and Healthy.

GitOps repository: https://github.com/osovetovs/goit-devops-gitops

Jenkins updates the image tag on main. Argo CD automatically synchronizes the Helm chart.

## Verified results

- Jenkins build #1 successful
- ECR image build-1-af3ad841
- Argo CD Synced and Healthy
- Django HTTP 200
- PostgreSQL connected
- HPA 2–6 replicas at 70% CPU

## Cleanup

Remove application resources before destroying EKS. Preserve the shared Terraform backend or migrate state locally before destroying backend resources.
