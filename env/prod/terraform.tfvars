############################################
# AWS
############################################
aws_region = "us-east-1"


############################################
# TERRAFORM BACKEND (PRE-CREATED)
############################################

# These are NOT used directly in code,
# but MUST already exist before terraform init:
#
# S3 bucket: prod-terraform-state-bucket
# DynamoDB table: terraform-locks
#
# Terraform will FAIL if these are missing.



############################################
# NETWORKING
############################################
vpc_cidr = "10.0.0.0/16"

public_subnets = {
  pub_az1 = { cidr = "10.0.48.0/20", az = "us-east-1a" }
  pub_az2 = { cidr = "10.0.64.0/20", az = "us-east-1b" }
  pub_az3 = { cidr = "10.0.80.0/20", az = "us-east-1c" }
}

private_subnets = {
  priv_az1 = { cidr = "10.0.0.0/20",  az = "us-east-1a" }
  priv_az2 = { cidr = "10.0.16.0/20", az = "us-east-1b" }
  priv_az3 = { cidr = "10.0.32.0/20", az = "us-east-1c" }
}

############################################
# SECURITY
############################################

# Whitelisted public IPs allowed to access ALB (HTTPS)
# Replace with your office IP, VPN IP, or bastion IP
whitelist_ips = [
  "203.0.113.10/32",
  "198.51.100.25/32"
]

# Application port (ALB -> App)
app_port = 8080


############################################
# COMPUTE CONFIGURATION
############################################

# AMI ID for application instances
# Must exist in the selected AWS region
# Use Amazon Linux 2 or your custom AMI
ami_id = "ami-0abcdef1234567890"   # DUMMY AMI ID

# EC2 instance type for app nodes
instance_type = "t3.micro"



############################################
# TLS / HTTPS
############################################

# ACM certificate ARN (MUST EXIST BEFORE TERRAFORM RUN)
# Create this manually in ACM (us-east-1)
acm_cert_arn = "arn:aws:acm:us-east-1:123456789012:certificate/abcd-1234-efgh-5678"




############################################
# MONGODB ATLAS – AUTHENTICATION
############################################

# MongoDB Atlas API public key
# Generated in Atlas UI → Organization → Access Manager
atlas_public_key = "abcd1234public"

# MongoDB Atlas API private key
# KEEP THIS SECRET
atlas_private_key = "abcd1234private"


############################################
# MONGODB ATLAS – PROJECT & CLUSTER
############################################

# Atlas Project ID (must exist)
# Found in Atlas UI → Project Settings
atlas_project_id = "64abcdef1234567890abcd"

# MongoDB database username (app user)
mongo_username = "appuser"

# MongoDB database password
# Use a strong password
mongo_password = "StrongPassword123!"


############################################
# MONGODB ATLAS – PRIVATELINK
############################################

# Atlas PrivateLink SERVICE NAME
#
# IMPORTANT:
# 1. Create Private Endpoint in Atlas FIRST
# 2. Atlas will give you this service name
# 3. Paste it here
#
# Example format:
# com.amazonaws.vpce.us-east-1.vpce-svc-xxxxxxxx
atlas_service_name = "com.amazonaws.vpce.us-east-1.vpce-svc-0a1b2c3d4e5f"


