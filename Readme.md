# AWS + MongoDB Atlas PrivateLink Infrastructure (Terraform)

This project provisions a secure, multi-AZ AWS infrastructure with:

- Public **Application Load Balancer** (HTTPS, IP-whitelisted)
- **Three application EC2 instances** (one per AZ, private subnets)
- **No NAT Gateway / no internet access** from private subnets
- **MongoDB Atlas M30 replica set** (3 nodes, multi-AZ)
- **AWS PrivateLink (Interface VPC Endpoint)** for private MongoDB access
- End-to-end traffic flow exactly as defined in the architecture diagram

All infrastructure is created using **Terraform** with a modular structure.

---

## Architecture Summary

Traffic flow:

Client (Whitelisted IP)
→ ALB (Public Subnets)
→ App EC2 (Private Subnets, 3 AZs)
→ AWS VPC Interface Endpoint (PrivateLink)
→ MongoDB Atlas (M30 Replica Set, 3 AZs)



Key security characteristics:
- No public IPs on application instances
- No NAT Gateway
- MongoDB not exposed to the internet
- ALB access restricted to whitelisted IPs only

---

## Terraform Version Requirements

- Terraform **>= 1.5**
- AWS Provider **~> 5.x**
- MongoDB Atlas Provider **~> 1.17**

---

## Prerequisites (MUST BE DONE BEFORE RUNNING TERRAFORM)

Terraform **will fail** if these are not completed first.

---

### 1. AWS Prerequisites (Manual)

#### 1.1 S3 Bucket for Terraform State
Create an S3 bucket in `us-east-1`.

Example:
Bucket name: prod-terraform-state-bucket
Region: us-east-1


#### 1.2 DynamoDB Table for State Locking
Create a DynamoDB table:

Table name: terraform-locks
Partition key: LockID (String)


#### 1.3 ACM Certificate (HTTPS)
- Create a **public ACM certificate**
- Region **must be us-east-1**
- DNS validated
- Keep the **certificate ARN** ready

Terraform does **not** create ACM certificates.

---

### 2. MongoDB Atlas Prerequisites (Manual)

You must already have:

1. MongoDB Atlas account
2. Atlas **Project** created
3. **Billing enabled** (M30 is a paid tier)
4. Atlas API keys created:
   - Public key
   - Private key
5. **Private Endpoint created in Atlas**
   - Go to: Network Access → Private Endpoint
   - Choose AWS
   - Copy the **Service Name**, example:
     ```
     com.amazonaws.vpce.us-east-1.vpce-svc-xxxxxxxx
     ```

> Terraform creates the AWS VPC Endpoint,  
> but **you must approve the connection in Atlas manually**.

---

### 3. Local Environment

- AWS CLI configured (`aws configure`)
- Valid AWS credentials with permissions for:
  - VPC
  - EC2
  - ELBv2
  - ACM (read)
  - VPC Endpoints
- Internet access to AWS and MongoDB Atlas APIs

---

## Project Structure

terraform/
├── versions.tf # Terraform & provider versions
├── providers.tf # AWS & MongoDB Atlas providers
├── backend.tf # Remote state configuration (S3 + DynamoDB)
│
├── modules/
│ ├── vpc/ # VPC, subnets, route tables
│ ├── security/ # Security groups (ALB, App, MongoDB)
│ ├── alb/ # Application Load Balancer
│ ├── compute/ # EC2 application instances (3, one per AZ)
│ ├── mongodb/ # MongoDB Atlas M30 cluster
│ └── vpc-endpoint/ # AWS PrivateLink Interface Endpoint
│
└── envs/
└── prod/
├── main.tf # Wires all modules together
├── variables.tf # Environment-level variables
└── terraform.tfvars# Actual values (DO NOT COMMIT REAL SECRETS)


---

## Before Running Terraform (Checklist)

Confirm all of the following are true:

- [ ] S3 bucket exists
- [ ] DynamoDB table exists
- [ ] ACM certificate exists (us-east-1)
- [ ] Atlas project exists
- [ ] Atlas API keys created
- [ ] Atlas Private Endpoint created
- [ ] `terraform.tfvars` updated with real values

---

## Running Terraform

### Step 1: Initialize

```bash
cd terraform/envs/prod
terraform init


This will:

    Configure the remote backend
    Download providers
    Validate module structure


Step 2: Plan

    terraform plan


Review carefully:
    3 public subnets
    3 private subnets
    3 EC2 instances
    1 ALB
    1 VPC Endpoint
    1 MongoDB Atlas cluster

Step 3: Apply (First Run)
    terraform apply

This will:

    Create AWS infrastructure
    Create MongoDB Atlas cluster
    Create AWS VPC Endpoint





Manual Step After First Apply (REQUIRED)
--------------------------------------------

Approve PrivateLink in MongoDB Atlas
Go to MongoDB Atlas UI
Navigate to:

    Network Access → Private Endpoints

Find the pending AWS endpoint connection
Approve it
Terraform cannot auto-approve this step.



