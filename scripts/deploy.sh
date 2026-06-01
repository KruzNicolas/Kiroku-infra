#!/bin/bash
# =============================================================================
# Kiroku Production Deployment Script
# =============================================================================
# This script deploys the latest Kiroku images to a VPS.
#
# Prerequisites:
#   - Docker and Docker Compose installed
#   - Logged in to GHCR: docker login ghcr.io -u KruzNicolas
#   - .env file exists with production secrets
#
# Usage:
#   ./scripts/deploy.sh
#
# =============================================================================

set -euo pipefail
# set -e  : Exit immediately if any command fails
# set -u  : Treat unset variables as an error
# set -o pipefail : If a command in a pipeline fails, the whole pipeline fails

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "🚀 Kiroku Deployment"
echo "===================="
echo ""

# Check if .env exists
if [[ ! -f "$PROJECT_DIR/.env" ]]; then
    echo "❌ Error: .env file not found!"
    echo "   Copy .env.example to .env and fill in your production secrets."
    exit 1
fi

cd "$PROJECT_DIR"

echo "📦 Pulling latest images from GitHub Container Registry..."
docker compose pull

echo ""
echo "🔄 Restarting services..."
docker compose up -d --remove-orphans
# --remove-orphans cleans up containers for services that were removed from the compose file

echo ""
echo "⏳ Waiting for services to be healthy..."
sleep 5

echo ""
echo "📊 Container Status:"
docker compose ps

echo ""
echo "📝 Recent logs:"
docker compose logs --tail=20

echo ""
echo "✅ Deployment complete!"
echo ""
echo "Useful commands:"
echo "  View logs:        docker compose logs -f"
echo "  Restart API:      docker compose restart api"
echo "  Restart Bot:      docker compose restart bot"
echo "  Stop everything:  docker compose down"
