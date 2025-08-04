output "userpass_auth_path" {
  description = "Path where userpass auth method is mounted"
  value       = vault_auth_backend.userpass.path
}

output "policy_name" {
  description = "Name of the created policy"
  value       = vault_policy.readonly_browse_secrets.name
}

output "kv_mount_path" {
  description = "Path where KV secrets engine is mounted"
  value       = vault_mount.kv.path
}

output "user_creation_commands" {
  description = "CLI commands to create users with the policy"
  value = <<EOT
# Create users with the readonly-browse-secrets policy:

# Create user1
vault write auth/userpass/users/user1 \\
    password=secure-password-1 \\
    policies=readonly-browse-secrets

# Create user2  
vault write auth/userpass/users/user2 \\
    password=secure-password-2 \\
    policies=readonly-browse-secrets

# Create additional users
vault write auth/userpass/users/USERNAME \\
    password=PASSWORD \\
    policies=readonly-browse-secrets

# Test login
vault auth -method=userpass username=user1 password=secure-password-1

# Test permissions
vault kv list kv/                    # Should work (browsing)
vault kv get kv/example             # Should be denied (reading content)
EOT
}
