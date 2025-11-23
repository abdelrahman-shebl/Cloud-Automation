#!/bin/bash

# Update and install Docker using snap (simpler, provides docker-compose alias)
sudo apt update
sudo snap install docker

# Create directory for docker-compose files
mkdir -p /home/ubuntu/uptime-kuma

# Create docker-compose.yml file
cat > /home/ubuntu/uptime-kuma/docker-compose.yml << 'EOF'
version: "3.3"
services:
  uptime-kuma:
    image: louislam/uptime-kuma:latest
    container_name: uptime-kuma
    volumes:
      - uptime-kuma-data:/app/data
    ports:
      - "3001:3001"
    restart: always

volumes:
  uptime-kuma-data:
EOF

# Change ownership and start docker-compose
chown -R ubuntu:ubuntu /home/ubuntu/uptime-kuma
cd /home/ubuntu/uptime-kuma
docker compose up -d