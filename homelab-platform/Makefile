# ==============================
# Homelab Platform Makefile
# ==============================

.DEFAULT_GOAL := help

TERRAFORM_DIR := terraform/platform
# Vault config
VAULT_ID ?= homelab@~/.config/homelab/vault.pass

# Pull from vault at make-eval time (requires yq on PATH)
TF_VAR_proxmox_username := $(shell ansible-vault view platform/ansibleCreds.yml --vault-id "$(VAULT_ID)" | yq -r '.proxmox.username')
TF_VAR_proxmox_password := $(shell ansible-vault view platform/ansibleCreds.yml --vault-id "$(VAULT_ID)" | yq -r '.proxmox.password')

export TF_VAR_proxmox_username
export TF_VAR_proxmox_password


.PHONY: help render secrets-edit secrets-view secrets-sync tf-creds \
        tf-creds-env ansible-collections \
        day1 day1-network \
        tf-init tf-plan tf-apply \
        deploy-vyos \
        clean

help:
	@echo ""
	@echo "Homelab Platform Commands"
	@echo "-------------------------"
	@echo "make render            Render platform.yml into generated files"
	@echo "make secrets-edit      Edit vault secrets (platform/ansibleCreds.yml)"
	@echo "make secrets-view      View vault secrets (read-only)"
	@echo "make secrets-sync      Copy secrets into inventory (optional)"
	@echo "make tf-creds          Render Terraform creds from vault -> terraform/platform/creds.auto.tfvars"
	@echo "make tf-creds-env      Emit TF_VAR exports from vault (no files; pipe to Invoke-Expression)"
	@echo "make ansible-collections Install required Ansible collections"
	@echo ""
	@echo "Day-1 (Proxmox):"
	@echo "  make day1            Run Day-1 Proxmox setup (safe)"
	@echo "  make day1-network    Apply Proxmox networking (DANGEROUS)"
	@echo ""
	@echo "Day-2 (VyOS VM):"
	@echo "  make tf-init         Terraform init (platform)"
	@echo "  make tf-plan         Terraform plan (platform)"
	@echo "  make tf-apply        Terraform apply (platform)"
	@echo "  make deploy-vyos     Render + create VyOS VM"
	@echo ""
	@echo "Safety:"
	@echo "  - Terraform apply is never implicit"
	@echo "  - Networking changes are gated"
	@echo ""

# ------------------------------
# Render platform inputs
# ------------------------------
render:
	@echo ">> Rendering platform configuration"
	python3 tools/render_platform.py
	python3 tools/render_vyos_inventory.py

secrets-edit:
	@echo ">> Editing vault secrets (platform/ansibleCreds.yml)"
	ansible-vault edit platform/ansibleCreds.yml --vault-id $(VAULT_ID)

secrets-view:
	@echo ">> Viewing vault secrets (platform/ansibleCreds.yml)"
	ansible-vault view platform/ansibleCreds.yml --vault-id $(VAULT_ID)

secrets-sync:
	@echo ">> Copying vault secrets into inventory (ansible/inventory/group_vars/all.ansibleCreds.yml)"
	cp platform/ansibleCreds.yml ansible/inventory/group_vars/all.ansibleCreds.yml

ansible-collections:
	@echo ">> Installing Ansible collections"
	ansible-galaxy collection install -r ansible/requirements.yml

handoff-vyos:
	@echo ">> Rendering VyOS Ansible inventory"
	python3 tools/render_vyos_inventory.py

# ------------------------------
# Day-1: Proxmox foundation
# ------------------------------
day1: render
	@echo ">> Running Day-1 Proxmox configuration (safe)"
	ansible-playbook \
	  -i ansible/inventory/platform.ini \
	  ansible/playbooks/day1-proxmox.yml

# ------------------------------
# Day-1: Proxmox networking (dangerous)
# ------------------------------
day1-network: render
	@echo ">> WARNING: Applying Proxmox networking changes"
	@echo ">> This can disrupt connectivity if misconfigured"
	ansible-playbook \
	  -i ansible/inventory/platform.ini \
	  ansible/day1/proxmox.yml \
	  -e apply_networking=true

# ------------------------------
# Terraform (Platform)
# ------------------------------
tf-init:
	@echo ">> Terraform init (platform)"
	terraform -chdir=$(TERRAFORM_DIR) init

tf-plan: render
	@echo ">> Terraform plan (platform)"
	terraform -chdir=$(TERRAFORM_DIR) plan

tf-apply: render
	@echo ">> Terraform apply (platform)"
	terraform -chdir=$(TERRAFORM_DIR) apply

tf-destroy: render
	@echo ">> Terraform destroy (platform)"
	terraform -chdir=$(TERRAFORM_DIR) destroy

# ------------------------------
# Day-2: VyOS VM lifecycle only
# ------------------------------
deploy-vyos: render tf-init tf-apply
	@echo ">> VyOS VM deployed (Terraform)"


# ------------------------------
# Day-2: VyOS configuration
# ------------------------------

vyos-check: handoff-vyos
	@echo ">> Checking VyOS connectivity"
	ansible -i ansible/inventory/vyos.ini vyos -m ping

vyos-config: handoff-vyos
	@echo ">> Applying VyOS configuration (incremental)"
	ansible-playbook \
	  -i ansible/inventory/vyos.ini \
	  ansible/playbooks/day2-vyos.yml


# ------------------------------
# Cleanup helpers (optional)
# ------------------------------
clean:
	@echo ">> Nothing to clean yet"
