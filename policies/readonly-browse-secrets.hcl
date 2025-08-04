# Allow reading system information
path "sys/health" {
  capabilities = ["read"]
}

path "sys/seal-status" {
  capabilities = ["read"]
}

path "sys/version" {
  capabilities = ["read"]
}

# Allow reading auth methods
path "sys/auth" {
  capabilities = ["read"]
}

path "sys/auth/*" {
  capabilities = ["read"]
}

# Allow reading policies
path "sys/policies/acl" {
  capabilities = ["read"]
}

path "sys/policies/acl/*" {
  capabilities = ["read"]
}

# Allow reading mounts information
path "sys/mounts" {
  capabilities = ["read"]
}

path "sys/mounts/*" {
  capabilities = ["read"]
}

# Allow reading capabilities
path "sys/capabilities" {
  capabilities = ["read"]
}

path "sys/capabilities/*" {
  capabilities = ["read"]
}

# Allow reading namespaces (if using Vault Enterprise)
path "sys/namespaces" {
  capabilities = ["read"]
}

path "sys/namespaces/*" {
  capabilities = ["read"]
}

# For KV v1 secrets engines mounted at 'kv' path
# Allow listing (browsing) but not reading secret content
path "kv/*" {
  capabilities = ["list"]
}

# For KV v2 secrets engines mounted at 'kv' path
# Allow listing metadata but not reading secret data
path "kv/metadata/*" {
  capabilities = ["list", "read"]
}

path "kv/data/*" {
  capabilities = ["list"]
}

# Across all possible namespaces - KV v1
path "+/kv/*" {
  capabilities = ["list"]
}

# Across all possible namespaces - KV v2
path "+/kv/metadata/*" {
  capabilities = ["list", "read"]
}

path "+/kv/data/*" {
  capabilities = ["list"]
}

# For any other secrets engines that might be mounted
# Allow read access to non-kv paths (adjust as needed)
path "auth/*" {
  capabilities = ["read", "list"]
}

path "identity/*" {
  capabilities = ["read", "list"]
}

# Allow users to change their own password
path "auth/userpass/users/{{identity.entity.name}}" {
  capabilities = ["update"]
  allowed_parameters = {
    "password" = []
  }
}

# Allow users to read their own information
path "auth/userpass/users/{{identity.entity.name}}" {
  capabilities = ["read"]
}
