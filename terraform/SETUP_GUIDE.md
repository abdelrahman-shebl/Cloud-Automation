# Infrastructure & Deployment Setup Guide

This guide covers the complete setup for deploying Laravel backend and Uptime Kuma frontend with automated CI/CD.

## 📋 Prerequisites

- AWS Account with CLI configured
- Terraform >= 1.0
- GitHub repositories for Laravel and Uptime Kuma
- SSH key pair generated (already in `keys/` directory)

---

## 🏗️ Infrastructure Overview

### Resources Created:
- **VPC**: Custom VPC (`10.0.0.0/16`)
- **Subnets**: 
  - 1 public subnet (`10.0.1.0/24`) in `us-east-1a`
  - 2 private subnets for RDS in `us-east-1a` and `us-east-1b`
- **EC2 Instances**:
  - **Backend**: `t3.micro` (1 vCPU, 1GB RAM, 8GB disk) - Ubuntu 22.04
  - **Frontend**: `t3.micro` (1 vCPU, 1GB RAM, 8GB disk) - Ubuntu 22.04
- **RDS**: MySQL 8.0 `db.t3.micro` (private, no internet access)
- **Security Groups**: Configured for SSH, HTTP/HTTPS, MySQL
- **Internet Gateway & Route Tables**: For public subnet connectivity
- **CloudWatch Alarms**: CPU utilization monitoring (>50% threshold)
- **SNS Topic**: Email notifications for CloudWatch alarms

---

## 🚀 Step 1: Configure Terraform Variables

Before deploying, update `variables.tf` if needed:

```hcl
variable "region" {
  default = "us-east-1"  # Change if needed
}

variable "db_password" {
  default = "foobarbaz"  # ⚠️ CHANGE THIS for production!
}

variable "alert_email" {
  default = "your-email@example.com"  # ⚠️ CHANGE THIS to your actual email!
}
```

**Important**: Update `alert_email` with your actual email address to receive CPU utilization alerts.

---

## 🔧 Step 2: Update Backend Deploy Script

Edit `terraform/scripts/back-data.sh` and replace the placeholder with your Laravel repo:

```bash
# Line ~35: Update with your actual Laravel repository
git clone https://github.com/YOUR_USERNAME/YOUR_LARAVEL_REPO.git .
```

---

## 📦 Step 3: Deploy Infrastructure

```bash
cd terraform

# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply the configuration
terraform apply

# Save the outputs (you'll need these IPs for GitHub secrets)
terraform output
```

**Expected Outputs:**
```
back-ec2-ip = "x.x.x.x"
front-ec2-ip = "x.x.x.x"
alert_email = "your-email@example.com"
```

**⚠️ IMPORTANT - Confirm SNS Email Subscription:**

After `terraform apply`, AWS will send a confirmation email to the address you configured. You **must** click the confirmation link in that email to start receiving alerts. Check your spam folder if you don't see it within a few minutes.

Subject: *"AWS Notification - Subscription Confirmation"*

---

## 🔐 Step 4: Configure GitHub Secrets

### For Laravel Repository:
Navigate to: `Settings → Secrets and variables → Actions → New repository secret`

Add the following secrets:

| Secret Name | Value | Description |
|-------------|-------|-------------|
| `BACK_IP` | Output from `terraform output back-ec2-ip` | Backend EC2 public IP |
| `BACK_SSH_KEY` | Contents of `terraform/keys/key` (private key) | SSH private key |

### For Uptime Kuma Repository:
Add the following secrets:

| Secret Name | Value | Description |
|-------------|-------|-------------|
| `SSH_HOST` | Output from `terraform output front-ec2-ip` | Frontend EC2 public IP |
| `SSH_USER` | `ubuntu` | SSH username |
| `SSH_KEY` | Contents of `terraform/keys/key` (private key) | SSH private key |

---

## ✅ Step 5: Verify Deployments

### Backend (Laravel)
1. SSH into backend server:
   ```bash
   ssh -i terraform/keys/key ubuntu@<BACK_IP>
   ```

2. Check if Laravel is set up:
   ```bash
   ls -la /var/www/laravel-app/
   cat /var/www/laravel-app/.env
   ```

3. Test the deploy script manually:
   ```bash
   sudo bash /var/www/laravel-app/deploy.sh
   ```

### Frontend (Uptime Kuma)
1. SSH into frontend server:
   ```bash
   ssh -i terraform/keys/key ubuntu@<FRONT_IP>
   ```

2. Check Docker containers:
   ```bash
   cd ~/uptime-kuma
   docker-compose ps
   ```

3. Access Uptime Kuma in browser:
   ```
   http://<FRONT_IP>:3001
   ```

### CloudWatch Alarms
1. Verify alarms are configured:
   ```bash
   aws cloudwatch describe-alarms --alarm-names backend-ec2-cpu-high frontend-ec2-cpu-high
   ```

2. Test CPU alert (optional - this will trigger an alert):
   ```bash
   ssh -i terraform/keys/key ubuntu@<BACK_IP>
   # Generate CPU load
   yes > /dev/null &
   # Wait 5-10 minutes for alarm to trigger
   # Kill the process: killall yes
   ```

3. Check your email for alert notifications when CPU > 50%

---

## 🔄 Step 6: Test GitHub Actions

### Test Backend Deployment:
1. Make a change to your Laravel repository
2. Commit and push to `main` branch:
   ```bash
   git add .
   git commit -m "Test deployment"
   git push origin main
   ```
3. Check GitHub Actions tab for workflow execution
4. Verify changes are pulled and migrations run on EC2

### Test Frontend Deployment:
1. Push any change to Uptime Kuma repository's `main` branch
2. GitHub Actions will:
   - Run build step (echo "building...")
   - SSH to frontend server
   - Pull latest `louislam/uptime-kuma:latest` image
   - Restart containers

---

## 🔍 How It Works


### Backend Workflow (`laravel/.github/workflows/deploy.yml`)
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
- Triggers on push to `main`
- SSH to backend EC2
- Executes `/var/www/laravel-app/deploy.sh`:
   - `git pull origin main`
   - `composer install`
   - `php artisan migrate --force`
   - `php artisan optimize`

### Frontend Workflow (`uptime-kuma/.github/workflows/deploy.yml`)
```yaml
name: Frontend Build & Deploy


   push:
      branches: [ "master" ]

---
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
- Triggers on push to `master`
- Build job: runs `echo "building..."`
- Deploy job: SSH to frontend EC2
   - `docker compose pull` (gets latest image from Docker Hub)
   - `docker compose down && up -d`

## 🔒 Security Best Practices

1. **Database Password**: Change `db_password` in `variables.tf` before production
2. **SSH Keys**: Keep private keys secure, never commit to git
3. **Security Groups**: Currently allow SSH from `0.0.0.0/0` - restrict to your IP:
   ```hcl
   cidr_blocks = ["YOUR_IP/32"]
   ```
4. **RDS**: Already private (no public access) ✅

---

## 🗑️ Cleanup

To destroy all resources:

```bash
cd terraform
terraform destroy
```

⚠️ This will permanently delete all EC2 instances, RDS database, and associated resources.

---
