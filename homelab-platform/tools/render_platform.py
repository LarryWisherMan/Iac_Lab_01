#!/usr/bin/env python3
import os
import pathlib
import yaml

ROOT = pathlib.Path(__file__).resolve().parents[1]

def write(path: pathlib.Path, content: str):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content)

def main():
    platform_file = ROOT / "platform/platform.yml"
    if not platform_file.exists():
        raise FileNotFoundError(f"Missing {platform_file}")

    data = yaml.safe_load(platform_file.read_text())

    # ----------------------------
    # Render Ansible group_vars
    # ----------------------------
    group_vars_path = ROOT / "ansible/inventory/group_vars/all.yml"
    write(group_vars_path, yaml.safe_dump(data, sort_keys=False))

    # ----------------------------
    # Render Terraform tfvars (platform)
    # ----------------------------
    p = data["proxmox"]
    n = data["network"]
    vyos = data["router"]["vyos"]

    tfvars = f"""
proxmox_url          = "{p['api_endpoint']}"
proxmox_node         = "{p['node']}"

vyos = {{
  name            = "{vyos['name']}"
  vm_id           = {vyos['vmid']}
  template_vm_id  = {vyos['template_vmid']}
  datastore_id    = "{p['vm_storage']}"
  cpu_cores       = {vyos['cpu_cores']}
  memory_mb       = {vyos['memory_mb']}
  wan_bridge      = "{n['wan_bridge']}"
  lan_bridge      = "{n['trunk_bridge']}"
}}

vyos_ssh_public_key_file = "{os.path.relpath((ROOT / data['identity']['ssh'].get('key_dir', 'platform/secrets/ssh') / (data['identity']['ssh'].get('key_name', data['identity']['automation_user']) + '.pub')).resolve(), (ROOT / 'terraform/platform'))}"
""".strip() + "\n"

    tfvars_path = ROOT / "terraform/platform/terraform.tfvars"
    write(tfvars_path, tfvars)

    print("Rendered:")
    print(f" - {group_vars_path}")
    print(f" - {tfvars_path}")

if __name__ == "__main__":
    main()
