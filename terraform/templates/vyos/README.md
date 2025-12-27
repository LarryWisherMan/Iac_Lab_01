# VyOS template publishing (Proxmox)

This Terraform stack uploads the Packer-built VyOS image from `packer/vyos/iso/` to Proxmox, creates a VM from it, and marks it as a template for cloning.

## Prereqs
- Packer image built and checksum available (e.g., `packer/vyos/iso/vyos-1.5-stream-2025-Q2-generic-amd64.img` and `SHA256SUM`).
- Proxmox API token with rights to upload files and create VMs on the target node/storage.
- Terraform >= 1.6, provider `bpg/proxmox`.

## Usage
1) Copy `example.tfvars` to `terraform.tfvars` and fill in:
   - Proxmox API endpoint/token
   - Node/storage IDs
   - `vyos_image_path` and `vyos_image_sha256` (from `packer/vyos/iso/SHA256SUM`)
2) Init and apply:
   ```sh
   cd terraform
   terraform init
   terraform apply -var-file=terraform.tfvars
   ```
3) Result: a template VM (defaults: `vmid=9000`, name `vyos-1-5-template`) on the specified node/storage. Clone it and attach your cloud-init data when creating VMs.

Notes:
- The upload uses `proxmox_virtual_environment_file`; adjust storage/node to match your lab.
- If you build new images frequently, keep the filename stable or update the tfvars to point to the new artifact/checksum.
