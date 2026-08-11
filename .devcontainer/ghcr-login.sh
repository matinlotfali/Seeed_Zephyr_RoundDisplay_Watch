#!/bin/bash
set -e

# Check if already authenticated by attempting to inspect the image manifest
if docker manifest inspect ghcr.io/mistywest/mir02c_s32k344/zephyr-dev:amd64 &>/dev/null; then
    exit 0
fi

echo "GitHub Container Registry login required (one-time setup)."
echo ""
echo "You need a GitHub Personal Access Token (classic) with 'read:packages' scope."
echo ""
echo "To create one:"
echo "  1. Go to https://github.com/settings/tokens"
echo "  2. Click 'Generate new token (classic)'"
echo "  3. Set a note (e.g. 'ghcr read access')"
echo "  4. Check the 'read:packages' scope"
echo "  5. Click 'Generate token' and copy the token"
echo ""
echo "When prompted below, enter your GitHub username and paste the token as the password."
echo ""
docker login ghcr.io
