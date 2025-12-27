provider "proxmox" {
  endpoint = var.proxmox_url
  username = var.proxmox_username
  password = var.proxmox_password
  insecure = var.proxmox_tls_insecure
}

# Clone a VyOS VM from an existing template
resource "proxmox_virtual_environment_vm" "vyos_vm" {
  name      = var.vm_name
  node_name = var.proxmox_node
  vm_id     = var.vm_id
  tags      = var.vm_tags
  on_boot   = true

  clone {
    vm_id       = var.template_vm_id
    datastore_id = var.proxmox_vm_storage
    full        = true
  }

  cpu {
    cores = var.vm_cpu_cores
  }

  memory {
    dedicated = var.vm_memory_mb
  }

  network_device {
    bridge = var.vm_bridge
    model  = "virtio"
  }

  # Adjust cloud-init here if you want static IPs or user-data
  initialization {
    datastore_id = var.proxmox_vm_storage
    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }
  }

  agent {
    enabled = true
  }
}
