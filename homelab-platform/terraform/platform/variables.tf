variable "proxmox_url" {
  type = string
}

variable "proxmox_username" {
  type = string
}

variable "proxmox_password" {
  type      = string
  sensitive = true
}

variable "proxmox_tls_insecure" {
  type    = bool
  default = true
}

variable "proxmox_node" {
  description = "Primary Proxmox node"
  type        = string
}

variable "vyos" {
  description = "VyOS router configuration"
  type = object({
    name           = string
    vm_id          = number
    template_vm_id = number
    datastore_id   = string
    cpu_cores      = number
    memory_mb      = number
    wan_bridge     = string
    lan_bridge     = string
  })
}

variable "vyos_ssh_public_key_file" {
  description = "Path to SSH public key injected into VyOS user via cloud-init"
  type        = string
  default     = null
}
