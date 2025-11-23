on:
jobs: 
on: 
jobs:

# Terraform AWS Infrastructure Implementation

This repository contains a complete Terraform configuration to provision a production-ready AWS infrastructure for a Laravel backend and Uptime Kuma frontend monitoring service, with automated deployment and monitoring.

## Features & Architecture

### Task Group A: Infrastructure
- **Custom VPC**: Isolated network (10.0.0.0/16) with public and private subnets
- **Backend EC2 Instance**: Ubuntu 22.04, t3.micro (1 vCPU, 1GB RAM, 8GB gp3 disk), public IP, runs Laravel on port 8000
- **Frontend EC2 Instance**: Ubuntu 22.04, t3.micro (1 vCPU, 1GB RAM, 8GB gp3 disk), public IP, runs Uptime Kuma on port 3001
- **RDS MySQL 8.0**: db.t3.micro, private subnets, not exposed to the internet

# Terraform AWS Infrastructure Implementation

---

## 1. Introduction
Welcome to the Terraform AWS Infrastructure project! This repository provisions a secure, automated environment for a Laravel backend and Uptime Kuma frontend monitoring service. Each section below guides you through the architecture, setup, automation, and monitoring features.


---

## 2. Architecture Overview
This implementation covers all requirements from Task Group A and B:

- **Custom VPC**: 10.0.0.0/16, public/private subnets
- **Backend EC2**: Ubuntu 22.04, t3.micro, 8GB gp3, public IP, Laravel on port 8000
- **Frontend EC2**: Ubuntu 22.04, t3.micro, 8GB gp3, public IP, Uptime Kuma on port 3001
- **RDS MySQL 8.0**: db.t3.micro, private subnets, no internet exposure
- **Security Groups**: Strict rules for backend, frontend, and RDS
- **Key Pair**: SSH access using your public key


---

## 3. File Structure & Components
Transitioning from architecture, let's look at how the codebase is organized:

- `provider.tf` — AWS provider setup
- `variables.tf` — Configurable variables
- `vpc.tf`, `subnet.tf`, `routes.tf` — Networking resources
- `back-ec2.tf`, `front-ec2.tf` — EC2 instance definitions
- `db.tf` — RDS MySQL instance
- `back-sg.tf`, `front-sg.tf`, `db-sg.tf` — Security groups
- `cloudwatch-alarms.tf` — CloudWatch CPU alarms
- `sns.tf` — SNS topic and email subscription
- `key-pair.tf` — SSH key pair resource
- `outputs.tf` — Outputs for IPs and alert info
- `scripts/back-data.sh` — Backend EC2 user-data (PHP, Composer, Laravel service)
- `scripts/front-data.sh` — Frontend EC2 user-data (Docker, Uptime Kuma)

![File Tree or VS Code Workspace](../screenshots/case of increasing the traffic.png)

---

## 4. Deployment Steps
Now that you understand the structure, here’s how to deploy:

1. **Configure AWS credentials**
2. **Edit `variables.tf`** for your email, DB password, etc.
3. **Initialize Terraform**
   ```bash
   terraform init
   ```
4. **Review the plan**
   ```bash
   terraform plan
   ```
5. **Apply the configuration**
   ```bash
   terraform apply
   ```
6. **Check outputs for public IPs**


---

## 5. Automation: GitHub Actions
Transitioning from infrastructure, let’s automate deployments:

- **Backend repo**: Add secrets `BACK_IP`, `BACK_SSH_KEY`
  - On push to main, SSH to backend EC2 and run `/var/www/laravel-app/deploy.sh` (pulls code, runs migrations)
- **Frontend repo**: Add secrets `SSH_HOST`, `SSH_USER`, `SSH_KEY`
  - On push to master, SSH to frontend EC2 and run Docker Compose to update/restart Uptime Kuma
- See workflow files in each repo for details
## 5. Automation: GitHub Actions
Transitioning from infrastructure, let’s automate deployments:

### Backend (Laravel) Repository
Add secrets `BACK_IP`, `BACK_SSH_KEY`.
On push to main, SSH to backend EC2 and run `/var/www/laravel-app/deploy.sh` (pulls code, runs migrations).

```yaml
name: Deploy Laravel

on:
   push:
      branches: [ main ]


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

### Frontend (Uptime Kuma) Repository
Add secrets `SSH_HOST`, `SSH_USER`, `SSH_KEY`.
On push to master, SSH to frontend EC2 and run Docker Compose to update/restart Uptime Kuma.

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


---

## 6. Monitoring & Alerts
After automation, monitoring keeps your system healthy:

- CloudWatch alarms for both EC2 instances
- SNS email subscription (confirm in your inbox)

![CloudWatch Alarms](../screenshots/cloud_watch.png)
![SNS Email Alert](../screenshots/email_subscription.png)
![Email from Backend Instance](../screenshots/email_from_1st_instance.png)
![Email from Frontend Instance](../screenshots/email_from_2nd_instance.png)

---

## 7. Accessing Your Services
With everything deployed, here’s how to access your apps:

- **Laravel**: http://[BACKEND_IP]:8000
- **Uptime Kuma**: http://[FRONTEND_IP]:3001
- **SSH**: `ssh ubuntu@[INSTANCE_IP]`

![Laravel Welcome Page](../screenshots/laravel.png)
![Uptime Kuma Dashboard](../screenshots/kuma.png)

---

## 8. Cleanup
When finished, destroy all resources:
```bash
terraform destroy
```

*Add a screenshot of a successful `terraform destroy` output here.*

---

## 9. Further Information
For more details, see comments in each `.tf` file and the scripts in `scripts/`. This implementation meets all requirements for automated deployment, monitoring, and secure AWS infrastructure.

---