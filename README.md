# AWS Infrastructure as Code with Terraform

**GoIT DevOps | Lesson 5**

Author: Oleg Sovetovs

## Overview

This project provisions AWS infrastructure using reusable Terraform
modules. It implements centralized state storage, network segmentation,
outbound internet connectivity and a private Docker image registry.

The infrastructure was deployed and verified in the AWS US East
(Ohio) region, `us-east-2`.

## Architecture

```mermaid
flowchart TD
    TF[Terraform] --> S3[S3 Remote State]
    TF --> DDB[DynamoDB State Locking]
    TF --> VPC[VPC 10.0.0.0/16]
    TF --> ECR[Private ECR Repository]

    VPC --> PUB[3 Public Subnets]
    VPC --> PRIV[3 Private Subnets]

    PUB --> PRT[Public Route Table]
    PRT --> IGW[Internet Gateway]
    IGW --> NET[Internet]

    PRIV --> RRT[Private Route Table]
    RRT --> NAT[NAT Gateway]
    NAT --> IGW

    ECR --> SCAN[Image Scanning]
```

## Project structure

```text
goit-devops/
├── main.tf
├── backend.tf
├── outputs.tf
├── .gitignore
├── .terraform.lock.hcl
├── README.md
└── modules/
    ├── s3-backend/
    │   ├── s3.tf
    │   ├── dynamodb.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── vpc/
    │   ├── vpc.tf
    │   ├── routes.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── ecr/
        ├── ecr.tf
        ├── variables.tf
        └── outputs.tf
```

## Requirements

- Terraform 1.14.8 or a compatible release supporting DynamoDB locking
- AWS CLI v2
- AWS provider 6.x
- Authenticated AWS credentials
- Permissions to manage S3, DynamoDB, VPC and ECR resources
- Bash-compatible terminal

## Terraform modules

### 1. S3 Backend

The `s3-backend` module creates centralized storage for Terraform
state files and a DynamoDB table for state locking.

Features:

- S3 bucket with a unique account-based name
- Bucket versioning
- AES256 server-side encryption
- Public access blocking
- DynamoDB on-demand billing
- String partition key named `LockID`
- State locking to prevent concurrent state modifications

| Parameter | Description |
|---|---|
| bucket_name | Unique S3 bucket name |
| table_name | DynamoDB state locking table |

The module exports the bucket name, URL, ARN and DynamoDB table details.

DynamoDB-based state locking is deprecated by HashiCorp but is
implemented here to meet the assignment requirements.

### 2. VPC

The `vpc` module provisions an isolated AWS network distributed
across three Availability Zones.

| Setting | Value |
|---|---|
| VPC name | lesson-5-vpc |
| CIDR | 10.0.0.0/16 |
| Region | us-east-2 |
| Public subnets | 3 |
| Private subnets | 3 |
| Internet Gateways | 1 |
| NAT Gateways | 1 |
| Elastic IP addresses | 1 |
| Custom route tables | 2 |

#### Subnet allocation

| Availability Zone | Public subnet | Private subnet |
|---|---|---|
| us-east-2a | 10.0.1.0/24 | 10.0.4.0/24 |
| us-east-2b | 10.0.2.0/24 | 10.0.5.0/24 |
| us-east-2c | 10.0.3.0/24 | 10.0.6.0/24 |

#### Routing

Public subnets use an Internet Gateway for internet connectivity.

Private subnets use a shared NAT Gateway located in the first
public subnet. This enables outbound IPv4 internet access without
assigning public IP addresses to private instances.

| Route table | Destination | Target |
|---|---|---|
| Public | 0.0.0.0/0 | Internet Gateway |
| Private | 0.0.0.0/0 | NAT Gateway |
| Both | 10.0.0.0/16 | Local VPC |

A single NAT Gateway reduces development costs. Production
deployments should evaluate one NAT Gateway per Availability Zone
for higher availability.

DNS support and DNS hostnames are enabled. Subnets include
Kubernetes load balancer discovery tags.

The module exports the VPC ID, subnet IDs, gateway IDs,
NAT public IP and route table IDs.

### 3. ECR

The `ecr` module creates a private Amazon Elastic Container
Registry repository for Docker images.

| Setting | Value |
|---|---|
| Repository name | lesson-5-ecr |
| Visibility | Private |
| Scan on push | Enabled |
| Encryption | AES256 |
| Tag mutability | MUTABLE |
| Force deletion | Disabled |

The repository policy delegates image pull permissions to the
current AWS account. IAM permissions determine which identities
can use those permissions.

The module exports the repository URL, ARN, name and registry ID.

## Deployment instructions

### 1. Clone the repository

```bash
git clone --branch lesson-5 https://github.com/osovetovs/goit-devops.git
cd goit-devops
```

### 2. Configure AWS authentication

Use an authenticated AWS profile with the necessary permissions.

```bash
export AWS_PROFILE=your-profile
export AWS_REGION=us-east-2

aws sts get-caller-identity
```

Replace `your-profile` with an existing AWS CLI profile.

Do not commit credentials or access keys.

### 3. Bootstrap the backend

The S3 bucket and DynamoDB table must exist before Terraform
can initialize the remote backend.

For a fresh deployment, temporarily disable the remote backend.

```bash
mv backend.tf backend.tf.disabled

terraform init

terraform plan -target=module.s3_backend -out=bootstrap.tfplan

terraform apply bootstrap.tfplan

terraform output
```

Retrieve the generated bucket name.

```bash
BUCKET_NAME=$(terraform output -raw s3_bucket_name)
```

Restore the backend configuration and replace the bucket name
with the bucket created in the current AWS account.

```bash
mv backend.tf.disabled backend.tf

sed -i -E \
  "s/^([[:space:]]*bucket[[:space:]]*=).*/\1 \"$BUCKET_NAME\"/" \
  backend.tf

terraform fmt
terraform init -migrate-state
```

Enter `yes` when prompted to migrate the local state to S3.

The bootstrap target is only required when creating the backend
for the first time.

### 4. Initialize Terraform

For subsequent deployments with an existing backend:

```bash
terraform init
```

### 5. Validate configuration

```bash
terraform fmt -check -recursive
terraform validate
```

### 6. Review the execution plan

```bash
terraform plan
```

Alternatively, save the execution plan for deployment.

```bash
terraform plan -out=infrastructure.tfplan
```

### 7. Deploy infrastructure

```bash
terraform apply infrastructure.tfplan
```

Interactive deployment is also supported.

```bash
terraform apply
```

Review the proposed changes before approving an interactive deployment.

### 8. Inspect deployed resources

```bash
terraform output
terraform state list
```

## Verification

### Verify VPC

```bash
aws ec2 describe-vpcs \
  --vpc-ids "$(terraform output -raw vpc_id)"
```

### Verify subnets

```bash
aws ec2 describe-subnets \
  --filters "Name=vpc-id,Values=$(terraform output -raw vpc_id)"
```

### Verify NAT Gateway

```bash
aws ec2 describe-nat-gateways \
  --nat-gateway-ids "$(terraform output -raw nat_gateway_id)"
```

### Verify ECR

```bash
aws ecr describe-repositories \
  --repository-names "$(terraform output -raw ecr_repository_name)"
```

### Verify remote state

```bash
aws s3api get-bucket-versioning \
  --bucket "$(terraform output -raw s3_bucket_name)"

aws dynamodb describe-table \
  --table-name "$(terraform output -raw dynamodb_table_name)"
```

### Detect configuration drift

```bash
terraform plan
```

Expected output after successful deployment:

```text
No changes. Your infrastructure matches the configuration.
```

## Deployment test results

The infrastructure was deployed to AWS and verified using
Terraform and AWS CLI.

| Resource | Quantity | Verification |
|---|---:|---|
| S3 bucket | 1 | Passed |
| S3 versioning configuration | 1 | Passed |
| S3 encryption configuration | 1 | Passed |
| S3 public access block | 1 | Passed |
| DynamoDB table | 1 | Passed |
| VPC | 1 | Passed |
| Subnets | 6 | Passed |
| Internet Gateway | 1 | Passed |
| NAT Gateway | 1 | Passed |
| Elastic IP | 1 | Passed |
| Custom route tables | 2 | Passed |
| Route table associations | 6 | Passed |
| ECR repository | 1 | Passed |
| ECR repository policy | 1 | Passed |
| **Total managed resources** | **25** | **Passed** |

Terraform configuration validation succeeded.
The post-deployment execution plan reported no infrastructure drift.

## Infrastructure cleanup

AWS NAT Gateways and public IPv4 addresses incur usage charges.
Remove unused infrastructure after testing.

### Remove application infrastructure

To retain the remote backend while removing the networking and
registry resources:

```bash
terraform destroy -target=module.vpc -target=module.ecr
```

Review the plan and confirm that only the intended resources
are scheduled for deletion.

The ECR repository must be empty before deletion because
force deletion is disabled.

### Remove the complete infrastructure

Before deleting the backend, migrate Terraform state back
to local storage.

```bash
mv backend.tf backend.tf.disabled

terraform init -migrate-state
```

Confirm the state migration and verify that the local state
contains all remaining managed resources.

```bash
terraform state list
```

Keep a secure local backup of the state.

The S3 bucket uses versioning. Before deleting the bucket,
remove all object versions and delete markers belonging to this
dedicated Terraform backend. Verify the local state first and
confirm that no other project relies on this bucket.

Then execute:

```bash
terraform destroy
```

Review the destruction plan before confirming.

After successful cleanup, restore the backend configuration
for future deployments.

```bash
mv backend.tf.disabled backend.tf
```

A new deployment after complete removal requires the bootstrap
procedure described above.

## Security considerations

- AWS credentials are managed outside the repository.
- Terraform state is encrypted in S3.
- Public access to the state bucket is blocked.
- State versioning protects against accidental state replacement.
- DynamoDB provides state locking.
- Private subnets do not automatically assign public IP addresses.
- ECR image scanning is enabled.
- Terraform state files and saved execution plans are excluded
  from version control.
- The Terraform provider dependency lock file is committed
  for reproducible provider installation.

## Technology stack

- Terraform
- Amazon Web Services
- Amazon S3
- Amazon DynamoDB
- Amazon VPC
- Amazon ECR
- AWS CLI
- Git and GitHub
