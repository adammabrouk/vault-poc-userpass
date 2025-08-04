#!/bin/bash

# Vault User Management Script
# This script helps create and manage userpass users with the readonly-browse-secrets policy

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🔐 Vault Userpass User Management${NC}"
echo "=================================="

# Check if vault CLI is available
command -v vault >/dev/null 2>&1 || { 
    echo -e "${RED}❌ Vault CLI is required but not installed. Aborting.${NC}" >&2
    exit 1
}

# Check environment variables
if [ -z "$VAULT_ADDR" ]; then
    echo -e "${YELLOW}⚠️  VAULT_ADDR environment variable not set. Using default: http://localhost:8200${NC}"
    export VAULT_ADDR="http://localhost:8200"
fi

if [ -z "$VAULT_TOKEN" ]; then
    echo -e "${RED}❌ VAULT_TOKEN environment variable must be set. Aborting.${NC}"
    exit 1
fi

echo -e "${BLUE}📍 Vault Address: $VAULT_ADDR${NC}"

# Test Vault connectivity
echo -e "${BLUE}🔍 Testing Vault connectivity...${NC}"
vault status >/dev/null 2>&1 || { 
    echo -e "${RED}❌ Cannot connect to Vault server at $VAULT_ADDR${NC}"
    echo -e "${RED}   Please ensure Vault is running and VAULT_TOKEN is valid.${NC}"
    exit 1
}
echo -e "${GREEN}✅ Vault connectivity confirmed${NC}"

# Function to create a user
create_user() {
    local username=$1
    local password=$2
    
    echo -e "${BLUE}👤 Creating user: $username${NC}"
    
    vault write auth/userpass/users/$username \
        password="$password" \
        policies="readonly-browse-secrets"
    
    echo -e "${GREEN}✅ User $username created successfully${NC}"
    echo -e "${YELLOW}🔑 Login command: vault auth -method=userpass username=$username password=$password${NC}"
}

# Function to list users
list_users() {
    echo -e "${BLUE}📋 Listing userpass users:${NC}"
    vault list auth/userpass/users 2>/dev/null || echo "No users found"
}

# Function to update user password
update_password() {
    local username=$1
    local new_password=$2
    
    echo -e "${BLUE}🔄 Updating password for user: $username${NC}"
    
    vault write auth/userpass/users/$username/password \
        password="$new_password"
    
    echo -e "${GREEN}✅ Password updated for user $username${NC}"
}

# Function to delete user
delete_user() {
    local username=$1
    
    echo -e "${YELLOW}🗑️  Deleting user: $username${NC}"
    
    vault delete auth/userpass/users/$username
    
    echo -e "${GREEN}✅ User $username deleted${NC}"
}

# Function to test user permissions
test_user_permissions() {
    local username=$1
    local password=$2
    
    echo -e "${BLUE}🧪 Testing permissions for user: $username${NC}"
    
    # Login as the user
    VAULT_TOKEN=$(vault auth -method=userpass username=$username password=$password -format=json | jq -r '.auth.client_token')
    
    if [ "$VAULT_TOKEN" != "null" ] && [ -n "$VAULT_TOKEN" ]; then
        echo -e "${GREEN}✅ Login successful${NC}"
        
        # Test listing secrets (should work)
        echo -e "${BLUE}📂 Testing secret listing (should work):${NC}"
        vault kv list kv/ 2>/dev/null && echo -e "${GREEN}✅ Can list secrets${NC}" || echo -e "${YELLOW}⚠️  No secrets to list or permission denied${NC}"
        
        # Test reading secret content (should fail)
        echo -e "${BLUE}🔍 Testing secret reading (should be denied):${NC}"
        vault kv get kv/example 2>/dev/null && echo -e "${RED}❌ Unexpected: Can read secret content${NC}" || echo -e "${GREEN}✅ Correctly denied secret content access${NC}"
        
        # Test system health (should work)
        echo -e "${BLUE}💓 Testing system health access (should work):${NC}"
        vault status >/dev/null 2>&1 && echo -e "${GREEN}✅ Can access system status${NC}" || echo -e "${RED}❌ Cannot access system status${NC}"
        
    else
        echo -e "${RED}❌ Login failed${NC}"
    fi
}

# Main menu
case "${1:-menu}" in
    "create")
        if [ -z "$2" ] || [ -z "$3" ]; then
            echo -e "${RED}Usage: $0 create <username> <password>${NC}"
            exit 1
        fi
        create_user "$2" "$3"
        ;;
    "list")
        list_users
        ;;
    "update-password")
        if [ -z "$2" ] || [ -z "$3" ]; then
            echo -e "${RED}Usage: $0 update-password <username> <new_password>${NC}"
            exit 1
        fi
        update_password "$2" "$3"
        ;;
    "delete")
        if [ -z "$2" ]; then
            echo -e "${RED}Usage: $0 delete <username>${NC}"
            exit 1
        fi
        delete_user "$2"
        ;;
    "test")
        if [ -z "$2" ] || [ -z "$3" ]; then
            echo -e "${RED}Usage: $0 test <username> <password>${NC}"
            exit 1
        fi
        test_user_permissions "$2" "$3"
        ;;
    "menu"|*)
        echo -e "${BLUE}Available commands:${NC}"
        echo ""
        echo -e "${GREEN}📝 User Management:${NC}"
        echo "  $0 create <username> <password>      - Create a new user"
        echo "  $0 list                              - List all users"
        echo "  $0 update-password <user> <newpass> - Update user password"
        echo "  $0 delete <username>                 - Delete a user"
        echo ""
        echo -e "${GREEN}🧪 Testing:${NC}"
        echo "  $0 test <username> <password>        - Test user permissions"
        echo ""
        echo -e "${GREEN}💡 Manual Commands:${NC}"
        echo ""
        echo -e "${YELLOW}Create a user:${NC}"
        echo "  vault write auth/userpass/users/USERNAME \\"
        echo "      password=PASSWORD \\"
        echo "      policies=readonly-browse-secrets"
        echo ""
        echo -e "${YELLOW}Login as user:${NC}"
        echo "  vault auth -method=userpass username=USERNAME password=PASSWORD"
        echo ""
        echo -e "${YELLOW}Test permissions:${NC}"
        echo "  vault kv list kv/        # Should work (browsing)"
        echo "  vault kv get kv/example  # Should be denied (reading content)"
        echo "  vault status             # Should work (system info)"
        echo ""
        ;;
esac
