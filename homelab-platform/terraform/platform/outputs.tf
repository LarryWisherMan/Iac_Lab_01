output "vyos" {
  value = {
    name          = module.vyos_router.name
    vm_id         = module.vyos_router.vm_id
    node_name     = module.vyos_router.node_name
    mac_addresses = module.vyos_router.mac_addresses
  }
}
