output "vm_id" {
  description = "VyOS VM ID"
  value       = proxmox_virtual_environment_vm.this.vm_id
}

output "name" {
  description = "VyOS VM name"
  value       = proxmox_virtual_environment_vm.this.name
}

output "node_name" {
  description = "Proxmox node name"
  value       = proxmox_virtual_environment_vm.this.node_name
}

output "mac_addresses" {
  description = "MAC addresses of VyOS NICs (order matters: WAN, LAN)"
  value = [
    proxmox_virtual_environment_vm.this.network_device[0].mac_address,
    proxmox_virtual_environment_vm.this.network_device[1].mac_address,
  ]
}
