# VyOS VM from Template (lab)

This root module clones a VyOS VM from the template created by `terraform/templates/vyos`.

## Usage
1) Copy `terraform.tfvars.example` to `terraform.tfvars` and fill in your Proxmox API creds, target node, template ID, and VM details.
2) Run:
```sh
terraform init
terraform plan  -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

## Notes
- `template_vm_id` should point to the template created by the template stack (default there is 9000).
- The `initialization` block is set to DHCP. Adjust for static IPs or provide cloud-init user-data as needed.
- State for VMs is separate from templates to keep blast radius small.
