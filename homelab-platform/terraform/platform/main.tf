module "vyos_router" {
  source = "../modules/vyos-router"

  name           = var.vyos.name
  node_name      = var.proxmox_node
  vm_id          = var.vyos.vm_id
  template_vm_id = var.vyos.template_vm_id
  datastore_id   = var.vyos.datastore_id

  cpu_cores = var.vyos.cpu_cores
  memory_mb = var.vyos.memory_mb

  wan_bridge = var.vyos.wan_bridge
  lan_bridge = var.vyos.lan_bridge

  ssh_public_key_file = var.vyos_ssh_public_key_file
}
