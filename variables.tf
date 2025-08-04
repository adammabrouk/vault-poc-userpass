variable "vault_address" {
  description = "Vault server address"
  type        = string
  default     = "http://localhost:8200"
}

variable "vault_token" {
  description = "Vault token for authentication"
  type        = string
  sensitive   = true
  default     = ""
}
