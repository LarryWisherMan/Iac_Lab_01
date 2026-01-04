variable "pm_api_url" {
  type = string
}

variable "pm_api_token_id" {
  type      = string
  sensitive = true
}

variable "pm_api_token_secret" {
  type      = string
  sensitive = true
}

variable "proxmox_tls_insecure" {
  type    = bool
  default = true
}

# --- Configuration Variables (From your Intent) ---

variable "resource_pools" {
  description = "List of resource pools to create"
  type        = list(string)
}

variable "rbac_groups" {
  description = "List of RBAC groups and their permissions"
  type = list(object({
    id    = string
    role  = string
    pools = list(string)
  }))
}
