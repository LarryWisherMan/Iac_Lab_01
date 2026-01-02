#!/bin/vbash
# VyOS Lab Bootstrap Script
# Pattern: WAN + 802.1Q Trunk + VLANs + NAT + DHCP + DNS + Firewall
# Proxmox: single VLAN-aware bridge (vmbr0), tag per VM

source /opt/vyatta/etc/functions/script-template

########################################
# VARIABLES
########################################

# Interfaces
WAN_IF="eth0"
TRUNK_IF="eth1"

# WAN management (SSH allowed source)
WAN_SSH_MGMT_IP="192.168.68.74"

# Lab supernet
LAB_SUPERNET="10.0.0.0/16"

# VLAN DEFINITIONS
MGMT_VLAN_ID="10"
MGMT_SUBNET="10.0.10.0/24"
MGMT_GW="10.0.10.1"
MGMT_DHCP_START="10.0.10.50"
MGMT_DHCP_STOP="10.0.10.199"

INFRA_VLAN_ID="20"
INFRA_SUBNET="10.0.20.0/24"
INFRA_GW="10.0.20.1"
INFRA_DHCP_START="10.0.20.50"
INFRA_DHCP_STOP="10.0.20.199"

APP_VLAN_ID="30"
APP_SUBNET="10.0.30.0/24"
APP_GW="10.0.30.1"
APP_DHCP_START="10.0.30.50"
APP_DHCP_STOP="10.0.30.199"

########################################
# PHASE 1: INTERFACES & ROUTING
########################################

configure

# WAN
set interfaces ethernet $WAN_IF description 'HOME-WAN'
set interfaces ethernet $WAN_IF address dhcp

# Trunk (NO IP)
set interfaces ethernet $TRUNK_IF description 'PROXMOX-TRUNK'

commit

########################################
# PHASE 2: VLAN INTERFACES
########################################

# MGMT VLAN
set interfaces ethernet $TRUNK_IF vif $MGMT_VLAN_ID description 'MGMT'
set interfaces ethernet $TRUNK_IF vif $MGMT_VLAN_ID address $MGMT_GW/24

# INFRA VLAN
set interfaces ethernet $TRUNK_IF vif $INFRA_VLAN_ID description 'INFRA'
set interfaces ethernet $TRUNK_IF vif $INFRA_VLAN_ID address $INFRA_GW/24

# APP VLAN
set interfaces ethernet $TRUNK_IF vif $APP_VLAN_ID description 'APP'
set interfaces ethernet $TRUNK_IF vif $APP_VLAN_ID address $APP_GW/24

commit

########################################
# PHASE 3: SOURCE NAT
########################################

set nat source rule 100 description 'LAB-NAT'
set nat source rule 100 outbound-interface name $WAN_IF
set nat source rule 100 source address $LAB_SUPERNET
set nat source rule 100 translation address masquerade

commit

########################################
# PHASE 4: DHCP SERVER
########################################

# MGMT
set service dhcp-server shared-network-name MGMT subnet $MGMT_SUBNET subnet-id $MGMT_VLAN_ID
set service dhcp-server shared-network-name MGMT subnet $MGMT_SUBNET option default-router $MGMT_GW
set service dhcp-server shared-network-name MGMT subnet $MGMT_SUBNET option name-server $MGMT_GW
set service dhcp-server shared-network-name MGMT subnet $MGMT_SUBNET range 0 start $MGMT_DHCP_START
set service dhcp-server shared-network-name MGMT subnet $MGMT_SUBNET range 0 stop $MGMT_DHCP_STOP

# INFRA
set service dhcp-server shared-network-name INFRA subnet $INFRA_SUBNET subnet-id $INFRA_VLAN_ID
set service dhcp-server shared-network-name INFRA subnet $INFRA_SUBNET option default-router $INFRA_GW
set service dhcp-server shared-network-name INFRA subnet $INFRA_SUBNET option name-server $INFRA_GW
set service dhcp-server shared-network-name INFRA subnet $INFRA_SUBNET range 0 start $INFRA_DHCP_START
set service dhcp-server shared-network-name INFRA subnet $INFRA_SUBNET range 0 stop $INFRA_DHCP_STOP

# APP
set service dhcp-server shared-network-name APP subnet $APP_SUBNET subnet-id $APP_VLAN_ID
set service dhcp-server shared-network-name APP subnet $APP_SUBNET option default-router $APP_GW
set service dhcp-server shared-network-name APP subnet $APP_SUBNET option name-server $APP_GW
set service dhcp-server shared-network-name APP subnet $APP_SUBNET range 0 start $APP_DHCP_START
set service dhcp-server shared-network-name APP subnet $APP_SUBNET range 0 stop $APP_DHCP_STOP

commit

########################################
# PHASE 5: DNS FORWARDING
########################################

# Listen on all VLAN gateways
set service dns forwarding listen-address $MGMT_GW
set service dns forwarding listen-address $INFRA_GW
set service dns forwarding listen-address $APP_GW

set service dns forwarding allow-from $LAB_SUPERNET
set service dns forwarding name-server '1.1.1.1'
set service dns forwarding name-server '8.8.8.8'
set service dns forwarding cache-size '0'

commit

########################################
# PHASE 6: FIREWALL BASELINE
########################################

# Global state handling
set firewall global-options state-policy established action accept
set firewall global-options state-policy related action accept
set firewall global-options state-policy invalid action drop

# Default deny
set firewall ipv4 input filter default-action drop
set firewall ipv4 forward filter default-action drop

# ICMP to router
set firewall ipv4 input filter rule 1 action accept
set firewall ipv4 input filter rule 1 protocol icmp

# SSH from WAN (restricted)
set firewall ipv4 input filter rule 5 action accept
set firewall ipv4 input filter rule 5 inbound-interface name $WAN_IF
set firewall ipv4 input filter rule 5 protocol tcp
set firewall ipv4 input filter rule 5 destination port 22
set firewall ipv4 input filter rule 5 source address $WAN_SSH_MGMT_IP

# SSH from MGMT VLAN
set firewall ipv4 input filter rule 10 action accept
set firewall ipv4 input filter rule 10 inbound-interface name $TRUNK_IF.$MGMT_VLAN_ID
set firewall ipv4 input filter rule 10 protocol tcp
set firewall ipv4 input filter rule 10 destination port 22

# DNS from VLANs
for VLAN in $MGMT_VLAN_ID $INFRA_VLAN_ID $APP_VLAN_ID; do
  set firewall ipv4 input filter rule 30 action accept
  set firewall ipv4 input filter rule 30 inbound-interface name $TRUNK_IF.$VLAN
  set firewall ipv4 input filter rule 30 protocol udp
  set firewall ipv4 input filter rule 30 destination port 53
done

# DHCP from VLANs
for VLAN in $MGMT_VLAN_ID $INFRA_VLAN_ID $APP_VLAN_ID; do
  set firewall ipv4 input filter rule 40 action accept
  set firewall ipv4 input filter rule 40 inbound-interface name $TRUNK_IF.$VLAN
  set firewall ipv4 input filter rule 40 protocol udp
  set firewall ipv4 input filter rule 40 source port 68
  set firewall ipv4 input filter rule 40 destination port 67
done

# Allow VLANs to reach WAN
set firewall ipv4 forward filter rule 100 action accept
set firewall ipv4 forward filter rule 100 source address $LAB_SUPERNET
set firewall ipv4 forward filter rule 100 outbound-interface name $WAN_IF

commit

########################################
# FINALIZE
########################################

save
exit
