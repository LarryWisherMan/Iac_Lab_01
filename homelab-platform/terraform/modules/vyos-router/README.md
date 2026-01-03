# vyos-router Terraform module

Creates a VyOS router VM in Proxmox with:

- 1 WAN interface (DHCP)
- 1 LAN trunk interface (VLAN-aware bridge)

## Responsibilities

Terraform:
- VM lifecycle
- NIC attachment
- Initial reachability

Ansible:
- Interface configuration
- VLAN subinterfaces
- DHCP
- NAT
- Firewall rules

This module intentionally does NOT configure any VyOS networking beyond
WAN DHCP to ensure Ansible connectivity.
