resource "time_sleep" "wait_for_vm_boot" {
  create_duration = "100s"

  depends_on = [proxmox_virtual_environment_vm.this]
}

# 2. Re-read the VM state AFTER the wait
data "proxmox_virtual_environment_vm" "deployed_vm" {
  node_name = var.node_name
  vm_id     = var.vm_id

  depends_on = [time_sleep.wait_for_vm_boot]
}
