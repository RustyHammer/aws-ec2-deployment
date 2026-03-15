#!/usr/bin/env bash
# Script de deploiement sur EC2
# Usage: ./deploy.sh <image_name>
# Exemple: ./deploy.sh rustyhammer/java-app:1.0.3-42

set -euo pipefail

IMAGE=$1

if [ -z "$IMAGE" ]; then
    echo "Erreur: nom de l'image requis"
    echo "Usage: $0 <image_name>"
    exit 1
fi

echo "=== Deploiement de $IMAGE ==="

# Exporter pour docker-compose
export IMAGE

# Stopper les anciens containers
docker-compose -f docker-compose.prod.yaml down || true

# Puller la nouvelle image
docker pull "$IMAGE"

# Lancer les nouveaux containers
docker-compose -f docker-compose.prod.yaml up --detach

echo "=== Deploiement reussi ==="
docker-compose -f docker-compose.prod.yaml ps

# Nettoyer les anciennes images inutilisees
docker image prune -f
