#!/usr/bin/env bash

# Deploying our Django App via deploy.sh

set -euo pipefail

echo "--- Running deploy.sh ----"

echo "1. Checking Environment Variables"

if [ ! -f .env ]; then
    echo "ERROR: Environment variables missing!!"
    exit 1
else
    echo "INFO: Environment Variables Configured"
fi

echo "2. Checking Docker whether its installed or not"

if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
    echo "INFO: Docker and Docker Compose are already installed. Skipping installation."
else
    echo "WARN: Docker or Docker Compose not found. Installing..."
    sudo DEBIAN_FRONTEND=noninteractive apt-get update -y
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y ca-certificates curl
    
    echo "Adding Docker to Apt repository"

    sudo install -m 0755 -d /etc/apt/keyrings
    sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
    sudo chmod a+r /etc/apt/keyrings/docker.asc
    echo \
    "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
    $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
    sudo tee /etc/apt/sources.list.d/docker.list >/dev/null

    sudo DEBIAN_FRONTEND=noninteractive apt-get update -y
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
    docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

    DOCKER_VERSION=$(docker --version)
    echo "Docker Version Installed: $DOCKER_VERSION"

    DOCKER_COMPOSE_VERSION=$(docker compose --version)
    echo "Docker Compose Version Installed: $DOCKER_COMPOSE_VERSION"

    echo "Enabling Docker Systemd Service and Adding Docker to User Group"

    sudo systemctl enable --now docker
    sudo usermod -aG docker "$USER" || true
    
fi

echo "3. Buiding Docker Image via Docker Compose"

docker compose build

docker compose up -d

echo "4. Application Service Started"

echo "5. Run python manage.py migrate for Initial Migration in Django"

docker exec -it django-app python manage.py migrate --no-input

echo "Deployment Successful"

