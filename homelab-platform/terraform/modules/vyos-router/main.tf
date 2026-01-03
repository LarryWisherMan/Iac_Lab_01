terraform {
  required_providers {
    proxmox = {
      source = "bpg/proxmox"
    }
  }
}

resource "proxmox_virtual_environment_vm" "this" {
  name      = var.name
  node_name = var.node_name
  vm_id     = var.vm_id
  tags      = var.tags
  on_boot   = true

  clone {
    vm_id        = var.template_vm_id
    datastore_id = var.datastore_id
    full         = true
  }

  cpu {
    cores = var.cpu_cores
  }

  memory {
    dedicated = var.memory_mb
  }

  #
  # NIC 0 — WAN (DHCP)
  #
  network_device {
    bridge = var.wan_bridge
    model  = "virtio"
  }

  #
  # NIC 1 — LAN trunk (VLAN-aware bridge)
  #
  network_device {
    bridge = var.lan_bridge
    model  = "virtio"
  }

  #
  # Cloud-init
  # Purpose: ensure initial reachability ONLY
  #
  initialization {
    type = "nocloud"

    # WAN gets DHCP so Ansible can reach VyOS
    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }

    datastore_id = var.datastore_id

    dynamic "user_account" {
      for_each = var.ssh_public_key_file == null ? [] : [var.ssh_public_key_file]
      content {
        username = "vyos"
        keys     = [file(user_account.value)]
      }
    }
  }

  agent {
    enabled = true
    type    = "virtio"
  }
}
