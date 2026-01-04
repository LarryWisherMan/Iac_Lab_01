#terraform/modules/vyos-router/output.tf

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


output "wan_ip_address" {
  description = "The DHCP IPv4 address of the WAN interface (requires Guest Agent)"
  # We use the RESOURCE, not the DATA source.
  # [1][0] is usually WAN (eth0) because [0] is often the Loopback adapter.
  value = try(
    proxmox_virtual_environment_vm.this.ipv4_addresses[1][0],
    "IP not available (Run 'terraform refresh' after boot)"
  )
}


output "network_interface_names" {
  description = "The network interface names as reported by the Guest Agent"
  value = [
    proxmox_virtual_environment_vm.this.network_interface_names
  ]
}
