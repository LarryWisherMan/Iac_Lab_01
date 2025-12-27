# VyOS Image Pipeline for Proxmox

Packer builds a two-stage VyOS qcow2/image, Terraform uploads it to Proxmox and marks it as a template, and Ansible applies day-1 config to the Proxmox host.

## Layout
- `makefile` – root targets to drive Packer (via `packer/vyos/Makefile`) and Terraform.
- `packer/vyos/` – Packer HCL, scripts, and Makefile for building VyOS images.
- `terraform/` – Terraform stack to upload the built image and create a template VM.
- `ansible/` – Playbooks and roles for Proxmox base/network/SSH setup.

## Prereqs
- HashiCorp Packer and Terraform installed.
- QEMU/KVM available on the build host (nested virt enabled if building inside a VM).
- VyOS ISO placed at `packer/vyos/iso/vyos-1.5.0-amd64.iso` (adjust name/vars if different).
- Proxmox API user/token with rights to upload images and create VMs.
- Ansible control node with SSH access to the Proxmox host (inventory in `ansible/inventories/lab/hosts.yml`).

## Build the VyOS image (Packer)
From repo root, the Makefile delegates to `packer/vyos/Makefile`:
```sh
make packer-init           # packer init for all HCLs
make packer                # runs build1-1.5 then build2-1.5 (two-stage build)
# or individually:
make packer-build1
make packer-build2
```
Customize vars in `packer/vyos/vyos-1.5.pkrvars.hcl` or create `packer/vyos/local-vyos-1.5.pkrvars.hcl`. Runtime knobs (headless, ports, etc.) can go in `packer/vyos/.env` (copy from `example.env`).

Artifacts land in `packer/vyos/iso/` (qcow2/img plus checksums, e.g., `vyos-1.5.0-amd64.img` and `SHA256SUM`).

## Publish to Proxmox (Terraform)
1) Set `terraform/terraform.tfvars` with your Proxmox endpoint/auth, target node/storage, and the image info:
   - `vyos_image_path = "../packer/vyos/iso/vyos-1.5.0-amd64.img"`
   - `vyos_image_sha256 = "<sha256 from packer/vyos/iso/SHA256SUM>"`
2) Run from repo root (or `cd terraform`):
```sh
make tf-plan     # terraform plan -var-file=terraform.tfvars
make tf-apply    # uploads image, creates VM, marks as template
# make tf-destroy to remove the template
```

## Proxmox host config (Ansible)
- Day-1 base: `ansible/site.yml` (disables enterprise repo, installs base packages, creates automation user/SSH keys).
- Networking: `ansible/network.yml` (bridge config; non-destructive, no auto-restart).
- Adjust inventory at `ansible/inventories/lab/hosts.yml` and group vars in `ansible/group_vars/all.yml`, then run e.g.:
```sh
ansible-playbook -i ansible/inventories/lab/hosts.yml ansible/site.yml
ansible-playbook -i ansible/inventories/lab/hosts.yml ansible/network.yml
```

## Typical Flow
1) Build VyOS image: `make packer`
2) Apply Ansible day-1 to Proxmox (optional but recommended)
3) Publish template: `make tf-apply`
4) Clone the template in Proxmox and attach your cloud-init data to create VMs.
