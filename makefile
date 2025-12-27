PACKER_DIR ?= packer/vyos
PACKER_MAKE ?= $(MAKE) -C $(PACKER_DIR)

TF_MAKE ?= $(MAKE) -C terraform
ANSIBLE ?= ansible-playbook
ANSIBLE_INV ?= ansible/inventories/lab/hosts.yml

.PHONY: packer packer-build1 packer-build2 packer-init packer-upgrade build tf-init tf-plan tf-apply tf-destroy tf-fmt ansible ansible-site ansible-network ansible-proxmox-api

packer:
	$(PACKER_MAKE) build2-1.5

packer-build1:
	$(PACKER_MAKE) build1-1.5

packer-build2: packer-build1
	$(PACKER_MAKE) build2-1.5

packer-init:
	$(PACKER_MAKE) init

packer-upgrade:
	$(PACKER_MAKE) upgrade

build: packer

tf-init:
	$(TF_MAKE) init

tf-plan:
	$(TF_MAKE) plan

tf-apply:
	$(TF_MAKE) apply

tf-destroy:
	$(TF_MAKE) destroy

tf-fmt:
	$(TF_MAKE) fmt

ansible: ansible-site ansible-network

ansible-site:
	$(ANSIBLE) -i $(ANSIBLE_INV) ansible/site.yml

ansible-network:
	$(ANSIBLE) -i $(ANSIBLE_INV) ansible/network.yml

ansible-proxmox-api:
	$(ANSIBLE) -i $(ANSIBLE_INV) ansible/proxmox-api.yml
