#!/bin/bash

# Deployment script for reader.market
# Run this from your local machine after committing changes

set -euo pipefail
SERVER="${READER_SSH_TARGET:?Set READER_SSH_TARGET to the deployment SSH alias}"
PROJECT_PATH="/var/www/reader.market"

echo "Starting deployment to $SERVER..."

# Only deploy an already reviewed, clean checkout.
if [ -n "$(git status --porcelain)" ]; then
    echo "Commit or set aside local changes before deploying." >&2
    exit 1
fi

# 2. Push to remote repository
echo "Pushing to remote..."
git push origin main

# 3. Deploy to server via rsync (alternative to git pull)
echo "Deploying files to server..."
rsync -avz --exclude 'node_modules' --exclude '.git' --exclude '.env*' --exclude '*.pem' --exclude '*.key' --exclude 'dist' --exclude 'dist-client' ./ "$SERVER":$PROJECT_PATH/

# 4. SSH commands to restart services
echo "Restarting services on server..."
ssh "$SERVER" << 'EOF'
set -euo pipefail
cd /var/www/reader.market

# Install dependencies if package.json changed
if [ -f package.json ]; then
    npm install --production
fi

systemctl restart wz-reader-market.service && systemctl is-active --quiet wz-reader-market.service || exit 1

echo "Deployment completed!"
echo "Application is running at https://reader.market"
EOF

echo "Deployment finished!"