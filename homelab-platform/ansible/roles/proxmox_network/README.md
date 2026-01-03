# proxmox_network (Day-1)

## Purpose
Inspect and (optionally) enforce Proxmox host networking:
- Linux bridges
- VLAN-aware trunk bridge
- Physical NIC attachment

## Blast Radius
HIGH

## Safety Rules
- Defaults to inspect-only
- Refuses mutation unless apply_networking=true
- Never changes management IP
- Never reboots implicitly

## Lifecycle
- Day-1 only
- Rarely re-run
