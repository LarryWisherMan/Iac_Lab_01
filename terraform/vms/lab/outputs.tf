output "vm_id" {
  description = "VM ID of the new VyOS VM"
  value       = proxmox_virtual_environment_vm.vyos_vm.vm_id
}

output "vm_name" {
  description = "Name of the new VyOS VM"
  value       = proxmox_virtual_environment_vm.vyos_vm.name
}
