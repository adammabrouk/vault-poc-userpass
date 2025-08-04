#!/bin/bash

# Vault Userpass Deployment Script
set -e

echo "🔐 Vault Userpass Authentication Setup"
echo "====================================="

# Check if required tools are installed
command -v terraform >/dev/null 2>&1 || { echo "❌ Terraform is required but not installed. Aborting." >&2; exit 1; }
command -v vault >/dev/null 2>&1 || { echo "❌ Vault CLI is required but not installed. Aborting." >&2; exit 1; }

# Check environment variables
if [ -z "$VAULT_ADDR" ]; then
    echo "⚠️  VAULT_ADDR environment variable not set. Using default: http://localhost:8200"
    export VAULT_ADDR="http://localhost:8200"
fi

if [ -z "$VAULT_TOKEN" ]; then
    echo "❌ VAULT_TOKEN environment variable must be set. Aborting."
    exit 1
fi

echo "📍 Vault Address: $VAULT_ADDR"

# Check if terraform.tfvars exists
if [ ! -f "terraform.tfvars" ]; then
    echo "⚠️  terraform.tfvars not found. Creating from example..."
    cp terraform.tfvars.example terraform.tfvars
    echo "📝 Please edit terraform.tfvars with your specific values before continuing."
    echo "   Especially update the user passwords and vault configuration."
    exit 1
fi

# Test Vault connectivity
echo "🔍 Testing Vault connectivity..."
vault status >/dev/null 2>&1 || { 
    echo "❌ Cannot connect to Vault server at $VAULT_ADDR"
    echo "   Please ensure Vault is running and VAULT_TOKEN is valid."
    exit 1
}
echo "✅ Vault connectivity confirmed"

# Initialize Terraform
echo "🚀 Initializing Terraform..."
terraform init

# Plan
echo "📋 Planning Terraform deployment..."
terraform plan

# Ask for confirmation
read -p "🤔 Do you want to apply this configuration? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "⚡ Applying Terraform configuration..."
    terraform apply -auto-approve
    
    echo ""
    echo "✅ Deployment completed successfully!"
    echo ""
    echo "📖 Next steps:"
    echo "1. Test login with: vault auth -method=userpass username=user1"
    echo "2. Try browsing secrets: vault kv list kv/"
    echo "3. Verify you cannot read secrets: vault kv get kv/example"
    echo ""
    echo "🔧 To manage users later:"
    echo "   vault write auth/userpass/users/newuser password=password policies=readonly-browse-secrets"
    echo ""
else
    echo "❌ Deployment cancelled"
    exit 1
fi
