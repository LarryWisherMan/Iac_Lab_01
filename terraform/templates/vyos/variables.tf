variable "proxmox_url" {
  description = "Proxmox API endpoint, e.g. https://pve.example.com:8006/api2/json"
  type        = string
}

variable "proxmox_username" {
  description = "Proxmox username, e.g. user@pve"
  type        = string
}

variable "proxmox_password" {
  description = "Proxmox user password"
  type        = string
  sensitive   = true
}

variable "proxmox_token_id" {
  description = "Proxmox API token ID, e.g. user@pve!token"
  type        = string
  sensitive   = true
}

variable "proxmox_token_secret" {
  description = "Proxmox API token secret"
  type        = string
  sensitive   = true
}

variable "proxmox_tls_insecure" {
  description = "Allow insecure TLS (set true for self-signed labs)"
  type        = bool
  default     = true
}

variable "proxmox_node" {
  description = "Proxmox node name to upload to"
  type        = string
}

variable "proxmox_upload_storage" {
  description = "Proxmox storage for file uploads (must be directory-based, e.g., local)"
  type        = string
  default     = "local"
}

variable "proxmox_vm_storage" {
  description = "Proxmox storage for VM disks (e.g., local-lvm)"
  type        = string
  default     = "local-lvm"
}

variable "vyos_image_path" {
  description = "Path to the Packer-built VyOS image (qcow2/img)"
  type        = string
}

variable "vyos_image_sha256" {
  description = "SHA256 checksum of the VyOS image"
  type        = string
}

variable "template_vm_id" {
  description = "VM ID to assign to the template"
  type        = number
  default     = 9000
}

variable "template_name" {
  description = "Name of the template VM"
  type        = string
  default     = "vyos-1-5-template"
}

variable "template_cpu_cores" {
  description = "vCPU cores for the template (clones can override)"
  type        = number
  default     = 2
}

variable "template_memory_mb" {
  description = "Memory (MB) for the template (clones can override)"
  type        = number
  default     = 2048
}

variable "template_bridge" {
  description = "Bridge to attach the NIC to in the template"
  type        = string
  default     = "vmbr0"
}
