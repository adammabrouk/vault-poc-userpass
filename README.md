# Vault Userpass Authentication with Read-Only Browse Policy

This Terraform configuration sets up a Vault userpass authentication method with a policy that allows:
- Read-only access to most Vault system information
- Browse (list) access to secrets but no read access to secret content
- Works across all namespaces for KV secrets engines mounted at `kv` path

## Prerequisites

1. **Vault Server**: A running Vault server
2. **Vault Token**: A Vault token with sufficient privileges to configure auth methods and policies
3. **Terraform**: Terraform installed on your system

## Configuration

### Environment Variables

Set the following environment variables:

```bash
export VAULT_ADDR="http://localhost:8200"
export VAULT_TOKEN="your-vault-root-token"
```

### Terraform Variables

Copy the example variables file and customize:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your specific values:

```hcl
vault_address = "http://your-vault-server:8200"
vault_token   = "your-vault-token"
user1_password = "secure-password-1"
user2_password = "secure-password-2"
```

## Deployment

1. **Initialize Terraform**:
   ```bash
   terraform init
   ```

2. **Plan the deployment**:
   ```bash
   terraform plan
   ```

3. **Apply the configuration**:
   ```bash
   terraform apply
   ```

## What Gets Created

1. **Userpass Auth Method**: Mounted at `auth/userpass`
2. **Policy**: `readonly-browse-secrets` with restricted permissions (defined using `vault_policy_document` data source)
3. **KV Secrets Engine**: Mounted at `kv/` (for demonstration)
4. **Example Secret**: `kv/example` (for testing)

**Note**: Users are created manually via CLI after Terraform deployment.

## User Management

After deploying the infrastructure with Terraform, create users using the Vault CLI:

### Quick User Creation

```bash
# Create a user with the readonly-browse-secrets policy
vault write auth/userpass/users/USERNAME \
    password=PASSWORD \
    policies=readonly-browse-secrets

# Example:
vault write auth/userpass/users/john \
    password=secure123 \
    policies=readonly-browse-secrets
```

### Using the Management Script

The repository includes a user management script for convenience:

```bash
# Make the script executable
chmod +x manage-users.sh

# Create a user
./manage-users.sh create john secure123

# List all users
./manage-users.sh list

# Test user permissions
./manage-users.sh test john secure123

# Update user password
./manage-users.sh update-password john newsecure456

# Delete a user
./manage-users.sh delete john

# Show all available commands
./manage-users.sh
```

## Policy Details

The `readonly-browse-secrets` policy provides:

### ✅ Allowed Operations:
- Read system health, version, and status
- Read auth methods and policies
- Read mount information
- List secrets (browse directory structure)
- Read metadata for KV v2 secrets engines
- Change own password

### ❌ Denied Operations:
- Read secret content/data
- Write or delete any secrets
- Modify system configuration
- Access other users' information

### Multi-Namespace Support:
The policy uses `+/kv/*` patterns to work across all namespaces in Vault Enterprise.

## Testing the Setup

After deployment, test the configuration:

### 1. Login with userpass:
```bash
vault auth -method=userpass username=john password=secure123
```

### 2. Test allowed operations:
```bash
# These should work (browsing/listing)
vault kv list kv/
vault auth list
vault policy list
vault sys health

# For KV v2, you can read metadata but not data
vault kv metadata get kv/example
```

### 3. Test denied operations:
```bash
# These should be denied
vault kv get kv/example
vault kv put kv/test value=secret
vault kv delete kv/example
```

## User Management Commands

### Create Users:
```bash
# Basic user creation
vault write auth/userpass/users/alice \
    password=alice123 \
    policies=readonly-browse-secrets

# Create user with additional policies (if needed)
vault write auth/userpass/users/bob \
    password=bob456 \
    policies=readonly-browse-secrets,other-policy
```

### Manage Existing Users:
```bash
# List all userpass users
vault list auth/userpass/users

# Read user information
vault read auth/userpass/users/alice

# Update user password
vault write auth/userpass/users/alice/password password=newalice789

# Delete a user
vault delete auth/userpass/users/alice

# Update user policies
vault write auth/userpass/users/alice policies=readonly-browse-secrets,new-policy
```

## Customization

### Policy Modifications:
The policy is defined using `vault_policy_document` data source in `main.tf`. Edit the data source rules to modify permissions, then run:

```bash
terraform apply
```

To add a new rule to the policy:
```hcl
# Add this to the vault_policy_document data source
rule {
  path         = "new/path/*"
  capabilities = ["read", "list"]
  description  = "Description of what this rule allows"
}
```

### Adding More Users:
Use the CLI commands above or the `manage-users.sh` script to add users as needed.

### Different KV Mount Paths:
If your secrets are mounted at different paths, update the policy data source rules accordingly:

```hcl
# For secrets mounted at 'secret/' instead of 'kv/'
rule {
  path         = "secret/*"
  capabilities = ["list"]
  description  = "Allow browsing secrets at secret/ mount"
}
```

## Security Considerations

1. **Password Management**: Use strong passwords and consider rotating them regularly
2. **Token Security**: Keep Vault tokens secure and use limited-privilege tokens when possible
3. **Network Security**: Use HTTPS for Vault communication in production
4. **Audit Logging**: Enable Vault audit logging to track access

## Cleanup

To remove all created resources:

```bash
terraform destroy
```

## Troubleshooting

### Common Issues:

1. **Permission Denied**: Ensure your Vault token has sufficient privileges
2. **Connection Refused**: Check that Vault server is running and accessible
3. **Policy Not Working**: Verify the policy syntax and test with `vault policy fmt`

### Debugging:

Enable Terraform debug logging:
```bash
export TF_LOG=DEBUG
terraform apply
```

Check Vault logs for more detailed error information.
