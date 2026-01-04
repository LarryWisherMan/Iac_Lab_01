############################################
# Pools (Dynamic)
############################################
resource "proxmox_virtual_environment_pool" "pools" {
  for_each = toset(var.resource_pools)
  pool_id  = each.key
}

############################################
# RBAC Groups (Dynamic)
############################################
resource "proxmox_virtual_environment_group" "groups" {
  for_each = { for g in var.rbac_groups : g.id => g }
  group_id = each.key
  comment  = "Managed by Terraform Layer 1"
}

############################################
# ACLs (The "Matrix" Logic)
############################################
# This flattens your YAML intent into a list of specific rules
locals {
  acl_bindings = flatten([
    for g in var.rbac_groups : [
      for p in g.pools : {
        group = g.id
        role  = g.role
        pool  = p
      }
    ]
  ])
}

resource "proxmox_virtual_environment_acl" "rbac" {
  for_each = {
    for b in local.acl_bindings : "${b.group}:${b.pool}" => b
  }

  path      = "/pool/${each.value.pool}"
  role_id   = each.value.role
  group_id  = each.value.group
  propagate = true

  depends_on = [
    proxmox_virtual_environment_pool.pools,
    proxmox_virtual_environment_group.groups,
  ]
}

# Add a Global Read-Only rule for Auditors if defined (Optional)
# Add a Global Read-Only rule for Auditors if defined (Optional)
resource "proxmox_virtual_environment_acl" "global_read" {
  # Logic: Only create this if 'pve-readonly' is in the groups list
  count = contains([for g in var.rbac_groups : g.id], "pve-readonly") ? 1 : 0

  path      = "/"
  role_id   = "PVEAuditor"
  group_id  = "pve-readonly"
  propagate = true

  # CRITICAL FIX: Explicitly tell Terraform to wait for groups to exist
  depends_on = [
    proxmox_virtual_environment_group.groups
  ]
}
