#!/usr/bin/env bash
# Script d'initialisation d'une instance EC2 Amazon Linux 2
# Execute une seule fois apres la creation de l'instance
# Usage: ssh ec2-user@<IP> < setup-ec2.sh

set -euo pipefail

echo "=== Mise a jour du systeme ==="
sudo yum update -y

echo "=== Installation de Docker ==="
sudo yum install -y docker
sudo systemctl start docker
sudo systemctl enable docker

# Ajouter ec2-user au groupe docker pour eviter d'utiliser sudo
sudo usermod -aG docker ec2-user

echo "=== Installation de Docker Compose ==="
COMPOSE_VERSION="v2.24.0"
sudo curl -SL "https://github.com/docker/compose/releases/download/${COMPOSE_VERSION}/docker-compose-linux-x86_64" \
    -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

echo "=== Verification ==="
docker --version
docker-compose --version

echo "=== Setup termine ==="
echo "IMPORTANT: Deconnectez-vous et reconnectez-vous pour que le groupe docker soit pris en compte"
echo "Commande: exit puis ssh ec2-user@<IP>"
