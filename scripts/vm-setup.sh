#!/bin/bash
# VM initial setup script — executed by Custom Script Extension via GitHub Actions
# AZ-400: Custom Script Extension replaces cloud-init for post-deployment VM configuration
set -euo pipefail

echo "[vm-setup] Starting VM configuration..."

# Update package index and install base tools
apt-get update -y
apt-get install -y curl git jq unzip ca-certificates lsb-release gnupg

# Install Azure CLI
echo "[vm-setup] Installing Azure CLI..."
curl -sL https://aka.ms/InstallAzureCLIDeb | bash

# Verify installations
echo "[vm-setup] Verifying installed tools..."
az version
git --version
jq --version

echo "[vm-setup] VM configuration completed."
