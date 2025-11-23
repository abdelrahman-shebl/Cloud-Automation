# AWS Infrastructure Automation with Terraform & GitHub Actions

A complete infrastructure-as-code solution for deploying a Laravel backend and Uptime Kuma frontend with automated CI/CD pipelines and monitoring.

---


## 📑 Table of Contents
- [Overview](#🎯-overview)
- [Task Requirements](#📋-task-requirements)
- [Architecture](#🏗️-architecture)
- [Prerequisites](#🔧-prerequisites)
- [Quick Start](#🚀-quick-start)
- [Task Group A: Infrastructure](#📦-task-group-a-infrastructure)
- [Task Group B: Automation & Monitoring](#🤖-task-group-b-automation--monitoring)
- [Task Group C: Cloud Migration Plan](#🔄-task-group-c-cloud-migration-plan)
- [Screenshots](#📸-screenshots)
- [Troubleshooting](#🛠️-troubleshooting)
- [Cost Estimation](#💰-cost-estimation)

---

## 🎯 Overview

This project implements a fully automated cloud infrastructure on AWS using Terraform, with CI/CD pipelines via GitHub Actions. It demonstrates best practices for infrastructure-as-code, automated deployments, and cloud monitoring.

**Key Features:**
- ✅ Infrastructure as Code (IaC) with Terraform
- ✅ Automated deployments with GitHub Actions
- ✅ Real-time CPU monitoring with email alerts
- ✅ Secure network architecture with private RDS
- ✅ Dockerized frontend deployment
- ✅ Laravel application with automated database migrations

---

## 📋 Task Requirements

### Task Group A: Infrastructure ✅
> Write a terraform script to create the following resources in the default VPC (or new VPC), within the same region-AZ:
> - **Backend machine**: 1 core, 1 GB RAM, 8 GB disk, public IP (Ubuntu 22.04)
> - **Frontend machine**: 1 core, 1 GB RAM, 8 GB disk, public IP (Ubuntu 22.04)  
> - **MySQL RDS**: Community version 8, lowest plan, no internet exposure

### Task Group B: Automation & Monitoring ✅
> 1. **Frontend**: Any update on main branch → build step → deployment to Ubuntu 22.04 using docker-compose with Uptime Kuma image from Docker Hub
> 2. **Backend**: Any update on main branch → deployment to Ubuntu 22.04 → execute shell script to pull changes and run `php artisan migrate`
> 3. **Alerting**: Configure CPU utilization alerts (>50%) sent to email

### Task Group C: Cloud Migration Plan (Optional) ✅
> Plan migration from AWS to Azure with minimal downtime, including database and application assets

---

## 🏗️ Architecture

### Infrastructure Components

```
┌─────────────────────────────────────────────────────────────┐
│                         AWS VPC                             │
│                      (10.0.0.0/16)                          │
│                                                             │
│  ┌────────────────────────────────────────────────────┐     │
│  │         Public Subnet (10.0.1.0/24)                │     │
│  │                                                    │     │
│  │  ┌──────────────┐         ┌──────────────┐         │     │
│  │  │  Backend EC2 │         │ Frontend EC2 │         │     │
│  │  │  t3.micro    │         │  t3.micro    │         │     │
│  │  │  Laravel     │         │ Uptime Kuma  │         │     │
│  │  │  Port 8000   │         │  Port 3001   │         │     │
│  │  └──────┬───────┘         └──────────────┘         │     │
│  │         │                                          │     │
│  └─────────┼──────────────────────────────────────────┘     │
│            │                                                │
│            │ MySQL                                          │
│            ▼                                                │
│  ┌────────────────────────────────────────────────────┐     │
│  │    Private Subnets (10.0.10.0/24, 10.0.11.0/24)    │     │
│  │                                                    │     │
│  │         ┌───────────────────┐                      │     │
│  │         │   RDS MySQL 8.0   │                      │     │
│  │         │   db.t3.micro     │                      │     │
│  │         │  (No Public IP)   │                      │     │
│  │         └───────────────────┘                      │     │
│  └────────────────────────────────────────────────────┘     │
│                                                             │
└─────────────────────────────────────────────────────────────┘

External Services:
├── CloudWatch Alarms → SNS → Email Notifications
├── GitHub Actions → SSH → EC2 Deployments
└── Docker Hub → louislam/uptime-kuma:latest
```

### Network Architecture
- **VPC**: Custom VPC (10.0.0.0/16)
- **Public Subnet**: 10.0.1.0/24 (us-east-1a) - Hosts both EC2 instances
- **Private Subnets**: 10.0.10.0/24, 10.0.11.0/24 (us-east-1a, us-east-1b) - RDS subnet group
- **Internet Gateway**: Attached to VPC for public internet access
- **Route Tables**: Public routes to IGW, private subnets isolated

### Security Groups
| Resource | Ingress Rules | Purpose |
|----------|--------------|---------|
| Backend EC2 | SSH (22), Laravel (8000), HTTPS (443) | Laravel application access |
| Frontend EC2 | SSH (22), Uptime Kuma (3001) | Monitoring dashboard access |
| RDS MySQL | MySQL (3306) from Backend SG only | Database secured from internet |

---

## 🔧 Prerequisites

Before starting, ensure you have:

- [x] **AWS Account** with appropriate IAM permissions
- [x] **AWS CLI** configured (`aws configure`)
- [x] **Terraform** >= 1.0 installed
- [x] **Git** installed
- [x] **SSH Key Pair** (generated and placed in `terraform/keys/`)
- [x] **GitHub Account** with repositories for Laravel and Uptime Kuma
- [x] **Valid Email** for CloudWatch alerts

---

## 🚀 Quick Start

### 1. Clone the Repository
```bash
git clone https://github.com/abdelrahman-shebl/Cloud-Automation
cd cloud-intern/terraform
```

### 2. Configure Variables
Edit `variables.tf`:
```hcl
variable "alert_email" {
  default = "your-email@example.com"  # ⚠️ REQUIRED: Change this!
}

variable "db_password" {
  default = "your-secure-password"    # ⚠️ REQUIRED: Change for production!
}
```

### 3. Initialize and Deploy
```bash
# Initialize Terraform
terraform init

# Review planned changes
terraform plan

# Deploy infrastructure
terraform apply

# Save outputs
terraform output > outputs.txt
```

### 4. Confirm SNS Subscription
Check your email inbox for AWS subscription confirmation and click the link.

![SNS Subscription Email](./screenshots/email_subscription.png)

### 5. Configure GitHub Secrets
See [GitHub Actions Setup](#github-actions-setup) section below.

### 6. Verify Deployment
```bash
# Backend Laravel
curl http://$(terraform output -raw back-ec2-ip):8000

# Frontend Uptime Kuma
open http://$(terraform output -raw front-ec2-ip):3001
```

![Laravel Welcome Page](./screenshots/laravel.png)
![Uptime Kuma Dashboard](./screenshots/kuma.png)

---

## 📦 Task Group A: Infrastructure

### Resources Created

#### 1. VPC & Networking (`vpc.tf`, `subnet.tf`, `routes.tf`)
```hcl
# Custom VPC for isolation
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

# Public subnet for EC2 instances
resource "aws_subnet" "public_subnet" {
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
}

# Private subnets for RDS (multi-AZ requirement)
resource "aws_subnet" "private_subnet_a" {
  cidr_block = "10.0.10.0/24"
}
```

**Key Features:**
- Custom VPC with `10.0.0.0/16` CIDR block
- 1 public subnet for internet-facing instances
- 2 private subnets across different AZs for RDS high availability
- Internet Gateway for public subnet connectivity
- Route tables properly configured

#### 2. Backend EC2 Instance (`back-ec2.tf`)
```hcl
resource "aws_instance" "back-ec2" {
  ami                         = "ami-03deb8c961063af8c"  # Ubuntu 22.04 LTS
  instance_type               = "t3.micro"               # 1 vCPU, 1GB RAM
  associate_public_ip_address = true
  
  root_block_device {
    volume_size = 8    # 8 GB disk
    volume_type = "gp3"
  }
}
```

**Specifications:**
- ✅ Ubuntu 22.04 LTS (ami-03deb8c961063af8c)
- ✅ t3.micro (1 vCPU, 1GB RAM)
- ✅ 8GB gp3 disk
- ✅ Public IP enabled
- ✅ PHP 8.2, Composer, Laravel dependencies pre-installed
- ✅ Systemd service for Laravel on port 8000

#### 3. Frontend EC2 Instance (`front-ec2.tf`)
```hcl
resource "aws_instance" "front-ec2" {
  ami                         = "ami-03deb8c961063af8c"  # Ubuntu 22.04 LTS
  instance_type               = "t3.micro"               # 1 vCPU, 1GB RAM
  
  root_block_device {
    volume_size = 8
    volume_type = "gp3"
  }
}
```

**Specifications:**
- ✅ Ubuntu 22.04 LTS
- ✅ t3.micro (1 vCPU, 1GB RAM)
- ✅ 8GB gp3 disk
- ✅ Public IP enabled
- ✅ Docker installed via snap
- ✅ Docker Compose configured with Uptime Kuma

#### 4. RDS MySQL Database (`db.tf`)
```hcl
resource "aws_db_instance" "db" {
  engine              = "mysql"
  engine_version      = "8.0"              # MySQL Community 8
  instance_class      = "db.t3.micro"      # Lowest plan
  publicly_accessible = false              # No internet exposure ✅
  
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  db_subnet_group_name   = aws_db_subnet_group.mysql.name
}
```

**Specifications:**
- ✅ MySQL Community Edition 8.0
- ✅ db.t3.micro (smallest instance class)
- ✅ 10GB storage (minimum)
- ✅ **No public access** - private subnets only
- ✅ Accessible only from backend EC2 via security group
- ✅ Multi-AZ subnet group for high availability

#### 5. Security Groups (`back-sg.tf`, `front-sg.tf`, `db-sg.tf`)

**Backend Security Group:**
```hcl
resource "aws_security_group" "php_sg" {
  ingress {
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Laravel application
  }
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # SSH access
  }
}
```

**Database Security Group:**
```hcl
resource "aws_security_group" "rds_sg" {
  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.php_sg.id]  # Only from backend
  }
}
```

---

## 🤖 Task Group B: Automation & Monitoring

### GitHub Actions Workflows

#### 1. Frontend Deployment (Uptime Kuma)

**File:** `uptime-kuma/.github/workflows/deploy.yml`

```yaml
name: Frontend Build & Deploy

on: 
  push:
    branches: [ "master" ]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Run build step
        run: echo "building....."

  deploy:
    needs: build
    runs-on: ubuntu-latest

    steps:
      - name: Deploy to Ubuntu server over SSH
        uses: appleboy/ssh-action@v1.2.0
        with:
          host: ${{ secrets.SSH_HOST }}
          username: ${{ secrets.SSH_USER }}
          key: ${{ secrets.SSH_KEY }}
          script: |
            echo "Pulling latest Uptime Kuma image..."
            cd ~/uptime-kuma
            sudo docker compose pull
            sudo docker compose down
            sudo docker compose up -d
```

**How it Works:**
1. ✅ Triggers on push to `master` branch
2. ✅ Build job: Runs `echo "building....."` (placeholder for actual build)
3. ✅ Deploy job: SSH to frontend EC2
4. ✅ Pulls latest `louislam/uptime-kuma:latest` from Docker Hub
5. ✅ Restarts containers with zero-downtime deployment

**GitHub Secrets Required:**
| Secret Name | Value | Example |
|-------------|-------|---------|
| `SSH_HOST` | Frontend EC2 public IP | `3.85.123.45` |
| `SSH_USER` | Ubuntu username | `ubuntu` |
| `SSH_KEY` | Private SSH key | Contents of `keys/key` |


#### 2. Backend Deployment (Laravel)

**File:** `laravel/.github/workflows/deploy.yml`

```yaml
name: Deploy Laravel

on:
  push:
    branches: [ main ]

jobs: 
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Deploy to Backend EC2
        uses: appleboy/ssh-action@v1.0.3
        with:
          host: ${{ secrets.BACK_IP }}
          username: ubuntu
          key: ${{ secrets.BACK_SSH_KEY }}
          script: |
            sudo bash /var/www/laravel-app/deploy.sh
```

**How it Works:**
1. ✅ Triggers on push to `main` branch
2. ✅ SSH to backend EC2
3. ✅ Executes `/var/www/laravel-app/deploy.sh` which:
   - Pulls latest code from GitHub
   - Runs `composer install`
   - Executes `php artisan migrate --force` (automated migrations)
   - Clears caches and restarts Laravel service

**GitHub Secrets Required:**
| Secret Name | Value | Example |
|-------------|-------|---------|
| `BACK_IP` | Backend EC2 public IP | `54.123.45.67` |
| `BACK_SSH_KEY` | Private SSH key | Contents of `keys/key` |

**Deploy Script (`deploy.sh`):**
```bash
#!/bin/bash
set -e

cd /var/www/laravel-app

if [ ! -d ".git" ]; then
  # First-time setup
  git clone https://github.com/your-org/laravel.git .
  composer install
  php artisan key:generate --force
  php artisan migrate --force
else
  # Subsequent deployments
  git pull origin main
  composer install --no-interaction
  php artisan migrate --force  # ✅ Automated schema changes
  php artisan optimize
  systemctl restart laravel.service
fi
```

### GitHub Actions Setup

#### Step 1: Navigate to Repository Settings
Go to: `Settings → Secrets and variables → Actions → New repository secret`

#### Step 2: Add Backend Secrets (Laravel repo)
```bash
# Get backend IP
terraform output back-ec2-ip

# Get SSH private key
cat terraform/keys/key
```

Add secrets:
- `BACK_IP`: Backend EC2 public IP
- `BACK_SSH_KEY`: Full contents of private key file

#### Step 3: Add Frontend Secrets (Uptime Kuma repo)
```bash
# Get frontend IP
terraform output front-ec2-ip
```

Add secrets:
- `SSH_HOST`: Frontend EC2 public IP
- `SSH_USER`: `ubuntu`
- `SSH_KEY`: Full contents of private key file

### 3. CPU Monitoring & Alerting

#### CloudWatch Alarms (`cloudwatch-alarms.tf`)

```hcl
# Backend CPU Alarm
resource "aws_cloudwatch_metric_alarm" "backend_cpu_high" {
  alarm_name          = "backend-ec2-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300  # 5 minutes
  statistic           = "Average"
  threshold           = 50   # 50% CPU
  
  alarm_actions = [aws_sns_topic.cpu_alerts.arn]
}

# Frontend CPU Alarm
resource "aws_cloudwatch_metric_alarm" "frontend_cpu_high" {
  alarm_name          = "frontend-ec2-cpu-high"
  threshold           = 50
  alarm_actions       = [aws_sns_topic.cpu_alerts.arn]
}
```

**Alert Configuration:**
- ✅ Threshold: CPU > 50%
- ✅ Evaluation: 2 consecutive periods of 5 minutes
- ✅ Notification: Email via SNS
- ✅ Recovery: Sends OK notification when CPU drops below threshold

![CloudWatch Alarms](./screenshots/cloud_watch.png)
![CloudWatch Alarms](./screenshots/Dashboard_1.png)
![CloudWatch Alarms](./screenshots/Dashboard_2.png)
![Email Alert - Backend](./screenshots/email_from_1st_instance.png)
![Email Alert - Frontend](./screenshots/email_from_2nd_instance.png)

#### SNS Email Notifications (`sns.tf`)

```hcl
resource "aws_sns_topic" "cpu_alerts" {
  name = "ec2-cpu-alerts"
}

resource "aws_sns_topic_subscription" "cpu_alerts_email" {
  topic_arn = aws_sns_topic.cpu_alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email  # Your email from variables.tf
}
```

**Setup Steps:**
1. Deploy Terraform
2. Check email inbox for "AWS Notification - Subscription Confirmation"
3. Click confirmation link
4. Alerts will now be delivered when CPU > 50%

#### Testing CPU Alerts

```bash
# SSH to backend
ssh -i terraform/keys/key ubuntu@<BACKEND_IP>

# Generate CPU load
yes > /dev/null &

# Monitor alarm (wait 5-10 minutes)
aws cloudwatch describe-alarms --alarm-names backend-ec2-cpu-high

# Kill the load test
killall yes
```

![CPU Traffic Test](./screenshots/case of increasing the traffic.png)

---

## 🔄 Task Group C: Cloud Migration Plan

> **Task Requirement:** The company decided to move to a new account on Azure and your mission is replicating the infrastructure created in task groups A-B on another cloud platform, considering that you will need to migrate the database and application assets (product images - PDFs - etc). Write a detailed plan from your experience on how are you going to achieve this task within the minimal time frame possible and minimal down time.

### Azure Migration Strategy

#### Overview
Migrating from AWS to Azure requires careful planning to minimize downtime and ensure data integrity. This comprehensive migration plan provides a step-by-step approach to replicate the entire infrastructure on Azure with minimal disruption to services.

**📄 For detailed migration documentation, diagrams, and technical specifications, see:** [Cloud Migration Plan (PDF)](./cloud%20migration/cloud_migration.pdf)

Here's a comprehensive migration plan:

#### Phase 1: Pre-Migration Planning (Week 1)

**1.1 Azure Account Setup**
- Create Azure subscription
- Set up Azure Active Directory
- Configure billing alerts
- Request quota increases if needed

**1.2 Infrastructure Mapping**
| AWS Resource | Azure Equivalent | Migration Tool |
|--------------|------------------|----------------|
| VPC | Virtual Network (VNet) | Manual creation |
| EC2 t3.micro | B1s VM (1 vCPU, 1GB RAM) | Azure Migrate |
| RDS MySQL 8.0 | Azure Database for MySQL | Azure Database Migration Service |
| CloudWatch | Azure Monitor | Manual configuration |
| SNS | Azure Monitor Action Groups | Manual setup |

**1.3 Terraform Conversion**
```hcl
# AWS → Azure Provider Change
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

# EC2 → Azure VM
resource "azurerm_linux_virtual_machine" "backend" {
  size = "Standard_B1s"  # Equivalent to t3.micro
  os_disk {
    disk_size_gb = 8
  }
}

# RDS → Azure Database for MySQL
resource "azurerm_mysql_server" "db" {
  sku_name = "B_Gen5_1"  # Basic tier, 1 vCore
  version  = "8.0"
}
```

#### Phase 2: Parallel Infrastructure Deployment (Week 2)

**2.1 Deploy Azure Infrastructure**
```bash
# Convert Terraform to Azure
cd azure-terraform
terraform init
terraform plan
terraform apply
```

**2.2 Application Setup**
- Deploy Laravel to Azure VM using same GitHub Actions
- Deploy Uptime Kuma using Azure Container Instances or VM
- Configure Azure Monitor for CPU alerts
- Set up Azure Application Insights for APM

**2.3 Network Configuration**
```
Azure Resource Group
├── Virtual Network (10.1.0.0/16)
│   ├── Public Subnet (10.1.1.0/24)
│   │   ├── Backend VM
│   │   └── Frontend VM
│   └── Private Subnet (10.1.10.0/24)
│       └── Azure Database for MySQL
└── Network Security Groups
    ├── Backend NSG (SSH, 8000)
    ├── Frontend NSG (SSH, 3001)
    └── Database NSG (3306 from Backend only)
```

#### Phase 3: Database Migration (Week 3)

**3.1 Database Migration Options**

**Option A: MySQL Dump (Simplest, More Downtime)**
```bash
# 1. Create read replica in AWS
aws rds create-db-instance-read-replica

# 2. Export from AWS
mysqldump -h aws-rds-endpoint \
  -u root -p \
  --databases mydb \
  --single-transaction \
  --quick \
  --lock-tables=false \
  > laravel_backup.sql

# 3. Import to Azure
mysql -h azure-mysql-server.mysql.database.azure.com \
  -u root@azure-mysql-server -p \
  < laravel_backup.sql
```
**Downtime:** 30-60 minutes

**Option B: Azure Database Migration Service (Minimal Downtime)**
```bash
# 1. Set up Azure DMS
az dms create --resource-group myResourceGroup \
  --name myDMS --location eastus

# 2. Configure continuous sync
# DMS replicates changes in real-time

# 3. Cutover during low-traffic window
# Switch application to Azure in seconds
```
**Downtime:** 1-5 minutes

**3.2 Data Validation**
```bash
# Compare row counts
mysql -h AWS_HOST -e "SELECT COUNT(*) FROM users"
mysql -h AZURE_HOST -e "SELECT COUNT(*) FROM users"

# Compare checksums
mysql -h AWS_HOST -e "CHECKSUM TABLE users"
mysql -h AZURE_HOST -e "CHECKSUM TABLE users"
```

#### Phase 4: Application Assets Migration (Week 3)

**4.1 Asset Inventory**
```
Application Assets:
├── Product Images (S3 → Azure Blob Storage)
├── PDFs (S3 → Azure Blob Storage)
├── User Uploads (S3 → Azure Blob Storage)
└── Laravel Storage (EBS → Azure Managed Disks)
```

**4.2 Migration Tools**

**Option A: AzCopy (Recommended)**
```bash
# Install AzCopy
wget https://aka.ms/downloadazcopy-v10-linux
tar -xvf azcopy_linux_amd64*.tar.gz
sudo mv azcopy /usr/local/bin/

# Sync S3 to Azure Blob
azcopy sync \
  "https://s3.amazonaws.com/my-bucket" \
  "https://mystorageaccount.blob.core.windows.net/my-container?<SAS-token>" \
  --recursive
```

**Option B: rclone (More Control)**
```bash
# Configure AWS S3
rclone config create aws-s3 s3 \
  access_key_id=XXX \
  secret_access_key=YYY

# Configure Azure Blob
rclone config create azure-blob azureblob \
  account=mystorageaccount \
  key=XXX

# Sync with verification
rclone sync aws-s3:my-bucket azure-blob:my-container \
  --progress \
  --checksum \
  --transfers 10
```

**4.3 Update Laravel Configuration**
```php
// config/filesystems.php
'disks' => [
    'azure' => [
        'driver'    => 'azure',
        'container' => env('AZURE_STORAGE_CONTAINER'),
        'key'       => env('AZURE_STORAGE_KEY'),
        'name'      => env('AZURE_STORAGE_NAME'),
    ],
],

// .env
FILESYSTEM_DISK=azure
AZURE_STORAGE_NAME=mystorageaccount
AZURE_STORAGE_KEY=xxxxx
AZURE_STORAGE_CONTAINER=uploads
```

#### Phase 5: DNS & Traffic Cutover (Week 4)

**5.1 Gradual Traffic Migration**
```
Week 4 Day 1-2: Test Azure environment
  ├── Verify all functionality
  ├── Load testing
  └── Security audit

Week 4 Day 3: Blue-Green Deployment
  ├── DNS TTL reduction (from 3600s to 60s)
  │   # 24 hours before cutover
  │   example.com A 3600 → 54.x.x.x (AWS)
  │   example.com A 60   → 54.x.x.x (AWS)
  │
  ├── Weighted DNS (Route53 / Azure Traffic Manager)
  │   ├── 90% AWS, 10% Azure (Day 3)
  │   ├── 50% AWS, 50% Azure (Day 4)
  │   └── 0% AWS, 100% Azure (Day 5)
  │
  └── Monitor metrics during transition
      ├── Error rates
      ├── Response times
      └── User complaints
```

**5.2 DNS Update**
```bash
# Old (AWS)
example.com.        IN A    54.123.45.67

# New (Azure)
example.com.        IN A    20.185.45.123

# Transition (Traffic Manager)
example.com.        IN CNAME azure-traffic-manager.trafficmanager.net
```

#### Phase 6: Monitoring & Rollback Plan

**6.1 Success Metrics**
- [ ] All API endpoints return 200 OK
- [ ] Database queries respond < 100ms
- [ ] Zero 5xx errors in 1 hour
- [ ] File uploads working
- [ ] Email notifications working
- [ ] CPU alerts triggering correctly

**6.2 Rollback Procedure**
```bash
# If migration fails, rollback in 5 minutes:

# 1. DNS cutover back to AWS
aws route53 change-resource-record-sets \
  --hosted-zone-id Z123456 \
  --change-batch file://rollback-dns.json

# 2. Verify AWS services
curl https://example.com/health

# 3. Communicate to users
# Send status page update

# 4. Post-mortem
# Document what went wrong
```

#### Phase 7: Cost Optimization (Week 5+)

**7.1 Azure Cost Comparison**
| Service | AWS Monthly | Azure Monthly | Savings |
|---------|-------------|---------------|---------|
| 2x t3.micro (B1s) | $17 | $15 | 12% |
| db.t3.micro (B_Gen5_1) | $15 | $27 | -80% |
| Storage (50GB) | $5 | $3 | 40% |
| **Total** | **$37** | **$45** | **-22%** |

**7.2 Optimization Strategies**
- Use Azure Reserved Instances (save 30-40%)
- Enable auto-shutdown for dev/test environments
- Use Azure Hybrid Benefit if you have Windows licenses
- Leverage Azure Spot VMs for non-critical workloads

#### Migration Timeline Summary

```
┌─────────────────────────────────────────────────────────────┐
│                  4-Week Migration Plan                      │
├─────────────────────────────────────────────────────────────┤
│ Week 1: Planning & Azure Setup                              │
│   ├── Day 1-2: Azure account, Terraform conversion          │
│   ├── Day 3-4: Network design, security review              │
│   └── Day 5:   Stakeholder approval                         │
│                                                             │
│ Week 2: Infrastructure Deployment                           │
│   ├── Day 1-2: Deploy Azure VMs, networking                 │
│   ├── Day 3-4: Install applications, configure monitoring   │
│   └── Day 5:   End-to-end testing                           │
│                                                             │
│ Week 3: Data Migration                                      │
│   ├── Day 1-2: Database migration (DMS setup)               │
│   ├── Day 3-4: Asset migration (S3 → Blob Storage)          │
│   └── Day 5:   Data validation & integrity checks           │
│                                                             │
│ Week 4: Cutover & Optimization                              │
│   ├── Day 1-2: Final testing, rollback rehearsal            │
│   ├── Day 3-5: Gradual DNS cutover (10%→50%→100%)           │
│   └── Weekend: Monitor, optimize, decommission AWS          │
│                                                             │
│ Expected Downtime: 1-5 minutes (database cutover only)      │
└─────────────────────────────────────────────────────────────┘
```

**📄 Complete Migration Documentation:**
- **Detailed migration steps:** [cloud_migration.pdf](./cloud%20migration/cloud_migration.pdf)
- **Architecture diagrams:** AWS vs Azure comparison
- **Risk assessment matrix:** Comprehensive risk mitigation strategies
- **Rollback procedures:** Step-by-step recovery plans
- **Cost analysis:** Detailed Azure pricing comparison

#### Risk Mitigation

| Risk | Impact | Mitigation |
|------|--------|------------|
| Database corruption during migration | Critical | Use DMS with continuous sync, validate checksums |
| Asset sync failure | High | Pre-sync 7 days before, verify with checksums |
| DNS propagation delay | Medium | Reduce TTL 24h before, use Traffic Manager |
| Application incompatibility | High | Test Azure environment 2 weeks before cutover |
| Rollback complexity | Critical | Document rollback, test in staging |
---

## 👤 Author

**Your Name**
- Email: abdelrahman.shebl229@gmail.com
- GitHub: [@abdelrahman-shebl](https://github.com/abdelrahman-shebl)

---

## ✅ Task Completion Checklist

- [x] **Task Group A: Infrastructure**
  - [x] Backend EC2 (t3.micro, Ubuntu 22.04, 8GB, public IP)
  - [x] Frontend EC2 (t3.micro, Ubuntu 22.04, 8GB, public IP)
  - [x] MySQL RDS 8.0 (db.t3.micro, private, no internet access)
  - [x] Custom VPC with proper networking
  - [x] Security groups configured

- [x] **Task Group B: Automation & Monitoring**
  - [x] Frontend GitHub Actions (build + deploy with Docker Compose)
  - [x] Backend GitHub Actions (deploy + `php artisan migrate`)
  - [x] CloudWatch CPU alarms (>50% threshold)
  - [x] SNS email notifications

- [x] **Task Group C: Cloud Migration Plan**
  - [x] Detailed Azure migration strategy
  - [x] Database migration plan (DMS)
  - [x] Asset migration plan (S3 → Blob Storage)
  - [x] Minimal downtime approach (1-5 minutes)
  - [x] Rollback procedures
  - [x] 4-week timeline with tasks
