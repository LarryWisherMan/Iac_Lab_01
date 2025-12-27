output "template_vm_id" {
  description = "VM ID of the VyOS template"
  value       = proxmox_virtual_environment_vm.vyos_template.vm_id
}

output "template_name" {
  description = "Name of the VyOS template"
  value       = proxmox_virtual_environment_vm.vyos_template.name
}
