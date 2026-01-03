# Homelab Platform – Infrastructure as Code

This repository defines the **foundational platform layer** for a homelab environment built on **Proxmox + VyOS**, using **Terraform, Ansible, Packer, and Make**.

It is intentionally designed to mirror a real **enterprise platform / landing‑zone repository**, not a hobby script:

* clear separation of blast radius
* explicit lifecycle phases
* declarative intent
* incremental rollout
* no hidden or implicit automation

This repo **does not manage application workloads**.
It provides **identity, connectivity, and management primitives** upon which workloads can later be layered.

If it’s not part of the platform itself, it does not belong here.

---

## Mental Model (Read This First)

At a high level:

* **`platform.yml` defines intent** (single source of truth)
* **`make` is the control plane** (human interface + guardrails)
* **render scripts translate intent → tool inputs**
* **Terraform provisions infrastructure**
* **Ansible configures systems**

No tool is allowed to invent configuration on its own.
Everything flows from `platform.yml`.

---

## High‑Level Architecture

```
┌────────────┐
│  Proxmox   │  ← Day‑1 (host foundation)
│  (Gen8)    │
└─────┬──────┘
      │
      │  vmbr0 (WAN)
      │  vmbr1 (802.1Q trunk)
      │
┌─────▼──────┐
│   VyOS     │  ← Day‑2 (routing, VLANs, DHCP, NAT)
│  Router    │
└─────┬──────┘
      │
      ├── VLAN 10 (mgmt)
      ├── VLAN 20 (infra)
      └── VLAN 30 (app)
```

---

## Core Principles

### Terraform Builds Infrastructure

* Proxmox VM provisioning
* No runtime polling
* No DHCP‑dependent logic
* No configuration drift management

Terraform is **creation‑only**, not a configuration engine.

---

### Ansible Configures Systems

* Proxmox Day‑1 hardening
* VyOS Day‑2+ network services
* Incremental, idempotent changes

Ansible assumes infrastructure already exists.

---

### `platform.yml` Is the Single Source of Truth

* Human‑authored intent
* Rendered into:

  * Terraform `tfvars`
  * Ansible inventories
  * Group variables
* Never duplicated
* Never overridden in playbooks

If it’s not in `platform.yml`, it doesn’t exist.

---

### Blast Radius Is Explicit

* Dangerous operations are gated
* Terraform apply is never implicit
* Networking changes require intent
* No combined Terraform + Ansible execution

---

## Repository Structure

```
homelab-platform/
├── platform/
│   ├── platform.yml              # Platform intent (source of truth)
│   └── secrets/                  # Encrypted secrets (Ansible Vault)
│
├── tools/
│   ├── render_platform.py        # platform.yml → tfvars + group_vars
│   └── render_vyos_inventory.py  # Terraform → Ansible handoff
│
├── terraform/
│   └── platform/
│       ├── main.tf               # VyOS VM definition
│       ├── outputs.tf            # Metadata for Ansible handoff
│       └── terraform.tfvars      # Generated (DO NOT EDIT)
│
├── ansible/
│   ├── inventory/
│   │   ├── platform.ini          # Proxmox hosts
│   │   ├── vyos.ini              # VyOS hosts (generated)
│   │   └── group_vars/
│   │       ├── all.yml           # Rendered platform intent
│   │       └── all.ansibleCreds.yml   # Vault‑encrypted secrets
│   │
│   ├── playbooks/
│   │   ├── day1-proxmox.yml      # Proxmox foundation
│   │   └── day2-vyos.yml         # VyOS configuration
│   │
│   └── roles/
│       ├── proxmox_base/
│       ├── proxmox_ssh/
│       ├── proxmox_network/
│       └── vyos/
│
├── packer/
│   └── vyos/                     # VyOS template build
│
└── Makefile                      # Control plane / guardrails
```

---

## Platform Lifecycle

### Day‑1: Proxmox Foundation (Low Risk)

* SSH hardening
* Automation user
* Package repositories
* Safe inspection of networking state

```bash
make day1
```

⚠️ **Networking changes are gated:**

```bash
make day1-network
```

---

### Day‑2: VyOS Router (Controlled Rollout)

#### 1. Provision the VM (Terraform)

```bash
make tf-init
make tf-plan
make tf-apply
```

This **only creates the VM**.
No configuration is applied.

---

#### 2. Verify Connectivity

```bash
make vyos-check
```

---

#### 3. Configure VyOS (Incremental)

```bash
make vyos-config
```

During bring‑up:

* WAN + trunk first
* VLANs added incrementally
* DHCP and NAT enabled last
* Firewall comes later

No lock‑outs. No surprises.

---

## Platform Intent (`platform.yml`)

All configuration flows from here:

```yaml
platform:
  name: homelab

identity:
  automation_user: platform-admin

network:
  supernet: 10.0.0.0/16
  vlans:
    - id: 10
      name: mgmt
      subnet: 10.0.10.0/24
    - id: 20
      name: infra
    - id: 30
      name: app

router:
  vyos:
    name: rtr-vyos-01
```

If it’s not here, it doesn’t exist.

---

## Secrets Management

* Stored under `platform/secrets/`
* Encrypted using **Ansible Vault**
* Loaded automatically via inventory
* Never referenced directly in playbooks

Secrets include:

* SSH private keys
* Provider credentials
* Future VPN / BGP / SNMP material

Secrets are **portable, versioned, and never committed in plaintext**.

---

## Safety Guarantees

* ❌ No implicit `terraform apply`

* ❌ No combined Terraform + Ansible steps

* ❌ No DHCP‑dependent Terraform logic

* ❌ No firewall automation until routing is proven

* ✅ Idempotent runs

* ✅ Explicit blast radius

* ✅ Re‑runnable from scratch

---

## What This Repo Is *Not*

* ❌ Not a workload repository
* ❌ Not Kubernetes automation
* ❌ Not CI‑first
* ❌ Not a demo script

Those come **after** the platform is stable.

---

## Future Extensions (Planned)

* Firewall policy as intent
* HA VyOS
* Per‑VLAN routing policies
* Workload landing zones
* External secret manager
* CI pipeline (plan‑only)

---

## Philosophy

> **Terraform builds.**
> **Ansible configures.**
> **Inventories define context.**
> **Intent lives in one place.**

This repo is designed to scale from:

> *“one Gen8 server” → “real platform practice”*
