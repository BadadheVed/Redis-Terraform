# Terraform AWS Infrastructure

This Terraform configuration deploys:

- VPC with public subnets
- EC2 instance in public subnet
- ElastiCache Redis cluster in public subnet
- Security groups for EC2 and Redis
- S3 backend for state management

## Prerequisites

1. AWS CLI configured with credentials
2. Terraform installed (v1.0+)
3. S3 bucket created for Terraform state
4. (Optional) DynamoDB table for state locking

## Setup

### 1. Configure S3 Backend

Edit `backend.tf` and update:

```hcl
bucket         = "your-terraform-state-bucket"  # Your S3 bucket name
region         = "ap-south-1"                     # Your region
dynamodb_table = "terraform-state-lock"          # Optional: for locking
```

### 2. Create S3 Bucket (if not exists)

```bash
aws s3 mb s3://your-terraform-state-bucket --region ap-south-1
aws s3api put-bucket-versioning \
  --bucket your-terraform-state-bucket \
  --versioning-configuration Status=Enabled
```

### 3. Create DynamoDB Table for State Locking (optional)

```bash
aws dynamodb create-table \
  --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
  --region ap-south-1
```

### 4. Update Variables

Edit `variables.tfvars`:

- Set your preferred region
- Update AMI ID for your region (if not ap-south-1)
- Uncomment and set `key_name` if you want SSH access
- Adjust instance types as needed

### 5. Initialize Terraform

```bash
terraform init
```

### 6. Plan Deployment

```bash
terraform plan -var-file="variables.tfvars"
```

### 7. Deploy Infrastructure

```bash
terraform apply -var-file="variables.tfvars"
```

## Outputs

After deployment, you'll get:

- `ec2_public_ip`: Public IP of EC2 instance
- `redis_endpoint`: Redis endpoint address
- `redis_port`: Redis port (6379)
- `ssh_command`: Command to SSH into EC2

## Connect to Redis

From EC2 instance:

```bash
redis-cli -h <redis_endpoint> -p 6379 ping
```

From your Go application, use the Redis URL:

```
redis://<redis_endpoint>:6379
```

## Update Go Application

Update your `.env` file or environment variables:

```bash
REDIS_URL=redis://<redis_endpoint>:6379
```

## Cleanup

```bash
terraform destroy -var-file="variables.tfvars"
```

## Important Notes

- Redis is in **public subnets** as requested, but secured by security groups
- Only EC2 can access Redis by default (security group rules)
- EC2 has public IP for easy access
- All resources are tagged with project name
- State is stored in S3 with encryption enabled

## Security Recommendations

For production:

1. Use private subnets for Redis
2. Enable Redis encryption at rest and in transit
3. Use AWS Secrets Manager for credentials
4. Enable VPC Flow Logs
5. Use NAT Gateway for private subnet internet access
6. Enable Redis AUTH token
7. Restrict EC2 SSH access to specific IPs
