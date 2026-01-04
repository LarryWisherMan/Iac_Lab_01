variable "pm_api_url" {}
variable "pm_api_token_id" { sensitive = true }
variable "pm_api_token_secret" { sensitive = true }
variable "proxmox_tls_insecure" {
  type    = bool
  default = true
}

variable "proxmox_node" {
  description = "Primary Proxmox node"
  type        = string
}

variable "vyos" {
  type = object({
    name            = string
    pool_id         = string # <-- NEW
    vm_id           = number
    template_vm_id  = number
    datastore_id    = string
    cpu_cores       = number
    memory_mb       = number
    wan_bridge      = string
    wan_mac_address = string
    lan_bridge      = string
  })
}

variable "ssh_public_key_file" {
  description = "Path to SSH public key injected into VyOS user via cloud-init"
  type        = string
  default     = null
}

module "vyos_router" {
  source         = "../modules/vyos-router"
  name           = var.vyos.name
  pool_id        = var.vyos.pool_id
  node_name      = var.proxmox_node
  vm_id          = var.vyos.vm_id
  template_vm_id = var.vyos.template_vm_id
  datastore_id   = var.vyos.datastore_id

  cpu_cores = var.vyos.cpu_cores
  memory_mb = var.vyos.memory_mb

  wan_bridge      = var.vyos.wan_bridge
  wan_mac_address = var.vyos.wan_mac_address
  lan_bridge      = var.vyos.lan_bridge

  ssh_public_key_file = var.ssh_public_key_file
}


#output vm details with wan and lan bridge details

output "vyos_router_details" {
  value = {
    vm_id                   = module.vyos_router.vm_id
    name                    = module.vyos_router.name
    wan_bridge              = var.vyos.wan_bridge
    lan_bridge              = var.vyos.lan_bridge
    wan_ip                  = module.vyos_router.wan_ip_address
    wan_mac                 = module.vyos_router.mac_addresses[0]
    lan_mac                 = module.vyos_router.mac_addresses[1]
    network_interface_names = module.vyos_router.network_interface_names
  }
}
