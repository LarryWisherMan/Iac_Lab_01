variable "name" {
  description = "VyOS VM name"
  type        = string
}

variable "node_name" {
  description = "Proxmox node name"
  type        = string
}

variable "vm_id" {
  description = "Static VM ID"
  type        = number
}

variable "template_vm_id" {
  description = "VyOS template VM ID"
  type        = number
}

variable "datastore_id" {
  description = "Datastore for VM disks"
  type        = string
}

variable "cpu_cores" {
  description = "Number of CPU cores"
  type        = number
  default     = 2
}

variable "memory_mb" {
  description = "Memory in MB"
  type        = number
  default     = 2048
}

variable "wan_bridge" {
  description = "Proxmox bridge for WAN (e.g. vmbr1)"
  type        = string
}

variable "wan_mac_address" {
  description = "MAC address for the WAN interface"
  type        = string
}

variable "lan_bridge" {
  description = "Proxmox bridge for LAN trunk (e.g. vmbr0)"
  type        = string
}

variable "ssh_public_key_file" {
  description = "Path to the SSH public key to inject into the VyOS user via cloud-init (optional)"
  type        = string
  default     = null
}

variable "tags" {
  description = "VM tags"
  type        = list(string)
  default     = ["vyos", "router"]
}

variable "pool_id" {
  description = "The Resource Pool ID to assign this VM to"
  type        = string
}
