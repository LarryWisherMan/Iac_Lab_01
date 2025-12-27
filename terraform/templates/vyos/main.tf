provider "proxmox" {
  endpoint = var.proxmox_url
  username = var.proxmox_username
  password = var.proxmox_password
  insecure = var.proxmox_tls_insecure
}

# Upload the Packer-built QCOW2/img into Proxmox storage
resource "proxmox_virtual_environment_file" "vyos_image" {
  content_type = "iso" # raw upload; will be converted/attached below
  datastore_id = var.proxmox_upload_storage
  node_name    = var.proxmox_node
  source_file {
    path     = var.vyos_image_path
    checksum = var.vyos_image_sha256
    insecure = var.proxmox_tls_insecure
  }
  overwrite = true
}

# Create a VM from the uploaded disk and mark it as a template
resource "proxmox_virtual_environment_vm" "vyos_template" {
  name      = var.template_name
  node_name = var.proxmox_node
  vm_id     = var.template_vm_id
  template  = true
  agent {
    enabled = true
  }
  bios    = "seabios"
  on_boot = false

  cpu {
    cores = var.template_cpu_cores
  }

  memory {
    dedicated = var.template_memory_mb
  }

  disk {
    datastore_id = var.proxmox_vm_storage
    file_id      = proxmox_virtual_environment_file.vyos_image.id
    interface    = "scsi0"
    iothread     = true
    discard      = "on"
    ssd          = true
  }

  network_device {
    bridge = var.template_bridge
    model  = "virtio"
  }

  initialization {
    datastore_id = var.proxmox_vm_storage
    # You can set default cloud-init values here if desired (user_data, etc.)
  }

  lifecycle {
    ignore_changes = [disk[0].file_id]
  }
}
