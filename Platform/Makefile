# ==============================================================================
# HOMELAB AUTOMATION CONTROLLER
# ==============================================================================

# --- Variables ---
# Physical Host Automation (Bootstrap)
ANSIBLE_BOOTSTRAP_DIR := bootstrap/ansible
INVENTORY_HOST        := $(ANSIBLE_BOOTSTRAP_DIR)/inventory/hosts.ini
PLAYBOOK_HOST         := $(ANSIBLE_BOOTSTRAP_DIR)/site.yml
VAULT_FILE            := $(ANSIBLE_BOOTSTRAP_DIR)/group_vars/vault.yml

# VM Automation (Router & Apps)
ANSIBLE_VM_DIR        := ansible
INVENTORY_VM          := $(ANSIBLE_VM_DIR)/inventory/hosts.yml
TF_PLATFORM_DIR       := terraform/1-platform
TF_CONN_DIR           := terraform/2-connectivity

# Tools
TERRAFORM := terraform
ANSIBLE   := ansible-playbook
JQ        := jq

# --- Secrets Handling ---
# Check if vault password file exists, otherwise ask
VAULT_PASS_ARG := $(shell test -f .vault_pass && echo "--vault-password-file .vault_pass" || echo "--ask-vault-pass")

# Extract Proxmox Credentials from Ansible Vault for Terraform
export TF_VAR_pm_api_token_id     := $(shell ansible-vault view $(VAULT_FILE) $(VAULT_PASS_ARG) | yq -r '.vault_pve_token_id')
export TF_VAR_pm_api_token_secret := $(shell ansible-vault view $(VAULT_FILE) $(VAULT_PASS_ARG) | yq -r '.vault_pve_token_secret')
export TF_VAR_pm_api_url          := https://192.168.68.59:8006/api2/json

.PHONY: help deps vault-init vault-edit run bootstrap \
        tf-plan-platform tf-apply-platform \
        tf-plan-conn tf-apply-conn \
        generate-inventory config-router

help: ## Show this help message
	@echo "Homelab Landing Zone - Automation Controller"
	@echo "Usage:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-25s\033[0m %s\n", $$1, $$2}'

# ==============================================================================
# 0. SETUP & DEPENDENCIES
# ==============================================================================
deps: ## Install required Python libs and Ansible Collections
	@echo "--- Installing Dependencies ---"
	pip3 install proxmoxer requests netaddr
	ansible-galaxy collection install community.general community.crypto ansible.posix community.proxmox vyos.vyos --upgrade
	@# Note: SSH keys are handled via ansible_ssh_private_key_file in group_vars, not ssh-agent here.

vault-init: ## Create the new encrypted vault file
	@echo "Creating new vault at $(VAULT_FILE)..."
	ansible-vault create $(VAULT_FILE)

vault-edit: ## Edit the encrypted secrets
	ansible-vault edit $(VAULT_FILE)

# ==============================================================================
# 1. PHYSICAL HOST (Layer 0)
# ==============================================================================
run: ## SAFE RUN: Configures Proxmox Users/Network (No Reboot)
	ansible-playbook $(PLAYBOOK_HOST) -i $(INVENTORY_HOST) $(VAULT_PASS_ARG)

bootstrap: ## DAY 1 RUN: Full Hardware Setup + Kernel Updates + Reboot
	@echo "⚠️  WARNING: This will update Microcode/GRUB and REBOOT the host!"
	@echo "Press Ctrl+C to cancel or Enter to continue..."
	@read _
	ansible-playbook $(PLAYBOOK_HOST) -i $(INVENTORY_HOST) $(VAULT_PASS_ARG) \
		-e "configure_hardware=true" \
		-e "allow_reboot=true"

# ==============================================================================
# 2. INFRASTRUCTURE: PLATFORM (Layer 1)
# ==============================================================================
tf-plan-platform: ## Plan: Cloud-Init, Snippets, Users
	terraform -chdir=$(TF_PLATFORM_DIR) plan

tf-apply-platform: ## Apply: Cloud-Init, Snippets, Users
	terraform -chdir=$(TF_PLATFORM_DIR) apply -auto-approve

# ==============================================================================
# 3. INFRASTRUCTURE: CONNECTIVITY (Layer 2)
# ==============================================================================
tf-plan-conn: ## Plan: Router VM (VyOS)
	terraform -chdir=$(TF_CONN_DIR) plan

tf-apply-conn: ## Apply: Router VM (VyOS)
	terraform -chdir=$(TF_CONN_DIR) apply -auto-approve

# ==============================================================================
# 4. CONFIGURATION: ROUTER (Layer 3)
# ==============================================================================
generate-inventory: ## Helper: Refresh State & Extract IP/MACs/Name
	@echo "--- [Terraform] Refreshing Connectivity Layer State ---"
	terraform -chdir=$(TF_CONN_DIR) refresh

	@echo "--- [Inventory] Generating Dynamic Hosts File ---"
	@mkdir -p $(ANSIBLE_VM_DIR)/inventory

	@# 1. Initialize the YAML file structure
	@printf "all:\n  children:\n" > $(INVENTORY_VM)

	@# ---------------------------------------------------------
	@# GROUP 1: ROUTERS (Dynamic from Terraform)
	@# ---------------------------------------------------------
	@printf "    routers:\n      hosts:\n" >> $(INVENTORY_VM)

	@# Dump Terraform JSON to temp file
	@cd $(TF_CONN_DIR) && $(TERRAFORM) output -json vyos_router_details > tf_out.json

	@# Extract variables and write to inventory
	@NAME=$$(jq -r '.name' $(TF_CONN_DIR)/tf_out.json); \
	 IP=$$(jq -r '.wan_ip' $(TF_CONN_DIR)/tf_out.json); \
	 WAN_MAC=$$(jq -r '.wan_mac' $(TF_CONN_DIR)/tf_out.json); \
	 LAN_MAC=$$(jq -r '.lan_mac' $(TF_CONN_DIR)/tf_out.json); \
	 echo "        $$NAME:" >> $(INVENTORY_VM); \
	 echo "          ansible_host: $$IP" >> $(INVENTORY_VM); \
	 echo "          ansible_user: vyos" >> $(INVENTORY_VM); \
	 echo "          tf_wan_mac: $$WAN_MAC" >> $(INVENTORY_VM); \
	 echo "          tf_lan_mac: $$LAN_MAC" >> $(INVENTORY_VM)

	@# ---------------------------------------------------------
	@# GROUP 2: HYPERVISORS (Static)
	@# ---------------------------------------------------------
	@printf "    hypervisors:\n      hosts:\n" >> $(INVENTORY_VM)
	@printf "        pve-01:\n" >> $(INVENTORY_VM)
	@printf "          ansible_host: 192.168.68.59\n" >> $(INVENTORY_VM)
	@printf "          ansible_user: root\n" >> $(INVENTORY_VM)

	@# Cleanup
	@rm $(TF_CONN_DIR)/tf_out.json
	@echo "Inventory generated at $(INVENTORY_VM)"

config-router: generate-inventory ## Configure Router: Interfaces, Firewall, NAT
	@echo "--- [Ansible] Configuring Router ---"
	cd $(ANSIBLE_VM_DIR) && $(ANSIBLE) playbooks/deploy_router.yml
