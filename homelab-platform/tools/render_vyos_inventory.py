#!/usr/bin/env python3
import json
import pathlib
import subprocess

ROOT = pathlib.Path(__file__).resolve().parents[1]
INV_PATH = ROOT / "ansible/inventory/vyos.ini"

def run(cmd):
    return subprocess.check_output(cmd, text=True).strip()

def main():
    tf_output = run([
        "terraform",
        "-chdir=terraform/platform",
        "output",
        "-json"
    ])

    data = json.loads(tf_output)

    if "vyos" not in data:
        raise RuntimeError(f"Expected 'vyos' output, got: {list(data.keys())}")

    # We do NOT resolve the IP here
    # Ansible will connect via discovered IP / SSH config
    INV_PATH.parent.mkdir(parents=True, exist_ok=True)
    INV_PATH.write_text(f"""[vyos]
rtr-vyos-01 ansible_host=192.168.68.64


[vyos:vars]
ansible_user=vyos
ansible_network_os=vyos
ansible_connection=network_cli
""")

    print(f"Rendered VyOS inventory: {INV_PATH}")
    print("VyOS host placeholder created")

if __name__ == "__main__":
    main()
