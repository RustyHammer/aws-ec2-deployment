#!/usr/bin/env bash
# EC2 Amazon Linux 2 instance initialization script
# Run once after creating the instance
# Usage: ssh ec2-user@<IP> < setup-ec2.sh

set -euo pipefail

echo "=== Updating the system ==="
sudo yum update -y

echo "=== Installing Docker ==="
sudo yum install -y docker
sudo systemctl start docker
sudo systemctl enable docker

# Add ec2-user to the docker group to avoid using sudo
sudo usermod -aG docker ec2-user

echo "=== Installing Docker Compose ==="
COMPOSE_VERSION="v2.24.0"
sudo curl -SL "https://github.com/docker/compose/releases/download/${COMPOSE_VERSION}/docker-compose-linux-x86_64" \
    -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

echo "=== Verification ==="
docker --version
docker-compose --version

echo "=== Setup complete ==="
echo "IMPORTANT: Log out and log back in for the docker group to take effect"
echo "Command: exit then ssh ec2-user@<IP>"
