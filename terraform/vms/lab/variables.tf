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

variable "proxmox_tls_insecure" {
  description = "Allow insecure TLS (set true for self-signed labs)"
  type        = bool
  default     = true
}

variable "proxmox_node" {
  description = "Proxmox node name to schedule the VM on"
  type        = string
}

variable "proxmox_vm_storage" {
  description = "Proxmox storage for VM disks (e.g., local-lvm)"
  type        = string
  default     = "local-lvm"
}

variable "template_vm_id" {
  description = "VM ID of the VyOS template to clone"
  type        = number
}

variable "vm_id" {
  description = "VM ID for the new VyOS VM"
  type        = number
}

variable "vm_name" {
  description = "Name for the new VyOS VM"
  type        = string
}

variable "vm_cpu_cores" {
  description = "vCPU cores for the VM"
  type        = number
  default     = 2
}

variable "vm_memory_mb" {
  description = "Memory (MB) for the VM"
  type        = number
  default     = 2048
}

variable "vm_bridge" {
  description = "Bridge to attach the NIC to"
  type        = string
  default     = "vmbr0"
}

variable "vm_tags" {
  description = "Optional VM tags"
  type        = list(string)
  default     = []
}
