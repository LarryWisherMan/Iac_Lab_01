terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.55"
    }
  }
}

provider "proxmox" {
  endpoint = var.pm_api_url

  # FIX: Ansible gave us the FULL ID ("user@pam!token").
  # BPG expects "FULL_ID=SECRET"
  api_token = "platform-admin@pam!terraform-plugin=${var.pm_api_token_secret}"

  insecure = var.proxmox_tls_insecure

  ssh {
    agent = true
  }
}
