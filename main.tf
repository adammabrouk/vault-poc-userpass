terraform {
  required_providers {
    vault = {
      source  = "hashicorp/vault"
      version = "~> 3.0"
    }
  }
}

provider "vault" {
  # Configuration will be taken from environment variables:
  # VAULT_ADDR, VAULT_TOKEN, etc.
}

# Enable userpass authentication method
resource "vault_auth_backend" "userpass" {
  type = "userpass"
  path = "userpass"
  
  description = "Userpass authentication method for read-only users"
}

# Create a policy document that allows read-only access to most resources
# but only browse (list) access to secrets
data "vault_policy_document" "readonly_browse_secrets" {
  # Allow reading system information
  rule {
    path         = "sys/health"
    capabilities = ["read"]
    description  = "Allow reading system health"
  }

  rule {
    path         = "sys/seal-status"
    capabilities = ["read"]
    description  = "Allow reading seal status"
  }

  rule {
    path         = "sys/version"
    capabilities = ["read"]
    description  = "Allow reading system version"
  }

  # Allow reading auth methods
  rule {
    path         = "sys/auth"
    capabilities = ["read"]
    description  = "Allow reading auth methods list"
  }

  rule {
    path         = "sys/auth/*"
    capabilities = ["read"]
    description  = "Allow reading auth method details"
  }

  # Allow reading policies
  rule {
    path         = "sys/policies/acl"
    capabilities = ["read"]
    description  = "Allow reading policies list"
  }

  rule {
    path         = "sys/policies/acl/*"
    capabilities = ["read"]
    description  = "Allow reading policy details"
  }

  # Allow reading mounts information
  rule {
    path         = "sys/mounts"
    capabilities = ["read"]
    description  = "Allow reading mounts list"
  }

  rule {
    path         = "sys/mounts/*"
    capabilities = ["read"]
    description  = "Allow reading mount details"
  }

  # Allow reading capabilities
  rule {
    path         = "sys/capabilities"
    capabilities = ["read"]
    description  = "Allow reading capabilities"
  }

  rule {
    path         = "sys/capabilities/*"
    capabilities = ["read"]
    description  = "Allow reading specific capabilities"
  }

  # Allow reading namespaces (if using Vault Enterprise)
  rule {
    path         = "sys/namespaces"
    capabilities = ["read"]
    description  = "Allow reading namespaces list"
  }

  rule {
    path         = "sys/namespaces/*"
    capabilities = ["read"]
    description  = "Allow reading namespace details"
  }

  # For KV v1 secrets engines mounted at 'kv' path
  # Allow listing (browsing) but not reading secret content
  rule {
    path         = "kv/*"
    capabilities = ["list"]
    description  = "Allow browsing KV v1 secrets but not reading content"
  }

  # For KV v2 secrets engines mounted at 'kv' path
  # Allow listing metadata but not reading secret data
  rule {
    path         = "kv/metadata/*"
    capabilities = ["list", "read"]
    description  = "Allow reading KV v2 metadata for browsing"
  }

  rule {
    path         = "kv/data/*"
    capabilities = ["list"]
    description  = "Allow listing KV v2 data paths but not reading content"
  }

  # Across all possible namespaces - KV v1
  rule {
    path         = "+/kv/*"
    capabilities = ["list"]
    description  = "Allow browsing KV v1 secrets across all namespaces"
  }

  # Across all possible namespaces - KV v2
  rule {
    path         = "+/kv/metadata/*"
    capabilities = ["list", "read"]
    description  = "Allow reading KV v2 metadata across all namespaces"
  }

  rule {
    path         = "+/kv/data/*"
    capabilities = ["list"]
    description  = "Allow listing KV v2 data across all namespaces"
  }

  # For any other secrets engines that might be mounted
  # Allow read access to non-kv paths (adjust as needed)
  rule {
    path         = "auth/*"
    capabilities = ["read", "list"]
    description  = "Allow reading auth information"
  }

  rule {
    path         = "identity/*"
    capabilities = ["read", "list"]
    description  = "Allow reading identity information"
  }

  # Allow users to change their own password
  rule {
    path         = "auth/userpass/users/{{identity.entity.name}}"
    capabilities = ["update"]
    description  = "Allow users to change their own password"
    allowed_parameter {
      key   = "password"
      value = []
    }
  }

  # Allow users to read their own information
  rule {
    path         = "auth/userpass/users/{{identity.entity.name}}"
    capabilities = ["read"]
    description  = "Allow users to read their own information"
  }
}

# Create the policy using the policy document
resource "vault_policy" "readonly_browse_secrets" {
  name   = "readonly-browse-secrets"
  policy = data.vault_policy_document.readonly_browse_secrets.hcl
}

# Users will be created manually via CLI
# See README.md for user creation instructions

# Example KV v2 secrets engine (you can enable this if needed)
resource "vault_mount" "kv" {
  path        = "kv"
  type        = "kv-v2"
  description = "KV v2 secrets engine for demonstration"
}

# Example secret (for testing purposes)
resource "vault_generic_secret" "example" {
  depends_on = [vault_mount.kv]
  path       = "kv/data/example"

  data_json = jsonencode({
    data = {
      username = "admin"
      password = "supersecret"
    }
  })
}
