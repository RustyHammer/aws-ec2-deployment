#!/usr/bin/env bash
# EC2 deployment script
# Usage: ./deploy.sh <image_name>
# Example: ./deploy.sh rustyhammer/java-app:1.0.3-42

set -euo pipefail

IMAGE=$1

if [ -z "$IMAGE" ]; then
    echo "Error: image name required"
    echo "Usage: $0 <image_name>"
    exit 1
fi

echo "=== Deploying $IMAGE ==="

# Export for docker-compose
export IMAGE

# Stop old containers
docker-compose -f docker-compose.prod.yaml down || true

# Pull the new image
docker pull "$IMAGE"

# Start the new containers
docker-compose -f docker-compose.prod.yaml up --detach

echo "=== Deployment successful ==="
docker-compose -f docker-compose.prod.yaml ps

# Clean up unused old images
docker image prune -f
