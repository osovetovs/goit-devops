# Universal Terraform Database Module

Supports RDS PostgreSQL, MySQL, Aurora PostgreSQL and Aurora MySQL.

## Usage

    module "rds" {
      source = "./modules/rds"
      use_aurora = false
      engine = "postgres"
      instance_class = null
      engine_version = null
      multi_az = false
      vpc_id = module.vpc.vpc_id
      subnet_ids = module.vpc.private_subnet_ids
      allowed_security_group_id = module.eks.cluster_security_group_id
    }

## Variables

| Variable | Default | Description |
|---|---|---|
| name | goit-db | Resource identifier |
| use_aurora | false | Enable Aurora cluster |
| engine | postgres | PostgreSQL or MySQL |
| engine_version | null | AWS default version |
| instance_class | null | Automatic instance selection |
| multi_az | false | Multi-AZ or Aurora replica |
| allocated_storage | 20 | Storage in GiB |
| db_name | goitdb | Database name |
| username | goitadmin | Master username |
| vpc_id | Required | Target VPC |
| subnet_ids | Required | Private subnets across AZs |
| allowed_security_group_id | Required | Authorized clients |
| backup_retention_period | 7 | Backup retention days |
| deletion_protection | true | Prevent accidental deletion |
| tags | {} | Additional AWS tags |

## Configuration

Set use_aurora to true for Aurora or false for standard RDS.
Set engine to postgres or mysql.
Set engine_version and instance_class to compatible AWS values.

Automatic instance selection uses db.t3.micro for RDS
and db.r6g.large for Aurora.

## Deployment

Requires AWS credentials, Terraform, the existing S3 backend
and admin_cidr configuration.

    terraform init
    terraform validate
    terraform plan -var="use_aurora=false" -var="db_engine=postgres"
    terraform plan -var="use_aurora=true" -var="db_engine=mysql"
    terraform apply

Review the plan before applying. Changing engines may require
resource replacement and data migration.

## Security

- Private subnets and restricted security groups
- Encrypted storage
- AWS Secrets Manager credentials
- Automated backups and final snapshots
- Engine-specific parameter groups

## Validation

All four configurations passed Terraform planning.
Standard RDS requires 5 resources and Aurora requires 7.
Database instances were not provisioned during testing.

## Cleanup

Disable deletion protection before removal.

    terraform destroy -target=module.rds

Review retained snapshots and preserve the shared backend.
