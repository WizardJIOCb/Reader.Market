#!/bin/bash
set -euo pipefail
: "${READER_SSH_TARGET:?Set READER_SSH_TARGET to the deployment SSH alias}"

# Deployment script for production server
echo "Starting deployment to production server..."

# Build the frontend
echo "Building frontend..."
npm run build

# Copy built files to production
echo "Copying files to production server..."
scp -r dist/* "$READER_SSH_TARGET":/var/www/reader.market/dist/

# Copy nginx config and reload
echo "Updating nginx configuration..."
scp reader.market.nginx "$READER_SSH_TARGET":/etc/nginx/sites-available/reader.market
ssh "$READER_SSH_TARGET" "nginx -t && systemctl reload nginx"

# Restart the server
echo "Restarting server..."
ssh "$READER_SSH_TARGET" "cd /var/www/reader.market && systemctl restart wz-reader-market.service && systemctl is-active --quiet wz-reader-market.service"

echo "Deployment completed!"