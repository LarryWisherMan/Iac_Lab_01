# Lightweight base with vscode user
FROM mcr.microsoft.com/devcontainers/base:ubuntu-22.04

USER root
ENV DEBIAN_FRONTEND=noninteractive


# Base utilities
RUN apt-get update && apt-get install -y \
    curl ca-certificates gnupg lsb-release software-properties-common \
    git make jq unzip \
    python3 python3-venv python3-pip \
    && rm -rf /var/lib/apt/lists/*


# QEMU + KVM (CRITICAL)
RUN apt-get update && apt-get install -y \
    qemu-system-x86 \
    qemu-utils \
    ovmf \
    bridge-utils \
    && rm -rf /var/lib/apt/lists/*


# HashiCorp repo (Terraform + Packer)
RUN curl -fsSL https://apt.releases.hashicorp.com/gpg | \
    gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg && \
    echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] \
    https://apt.releases.hashicorp.com $(. /etc/os-release && echo $UBUNTU_CODENAME) main" \
    > /etc/apt/sources.list.d/hashicorp.list && \
    apt-get update && \
    apt-get install -y terraform packer && \
    rm -rf /var/lib/apt/lists/*

# Ansible
RUN add-apt-repository -y ppa:ansible/ansible && \
    apt-get update && apt-get install -y ansible && \
    rm -rf /var/lib/apt/lists/*

# yq
ARG YQ_VER=v4.44.3
RUN curl -fsSL -o /usr/local/bin/yq \
    https://github.com/mikefarah/yq/releases/download/${YQ_VER}/yq_linux_amd64 && \
    chmod +x /usr/local/bin/yq

# SOPS
ARG SOPS_VER=v3.9.0
RUN curl -fsSL -o /tmp/sops.deb \
    https://github.com/getsops/sops/releases/download/${SOPS_VER}/sops_${SOPS_VER#v}_amd64.deb && \
    apt-get update && apt-get install -y /tmp/sops.deb && rm -f /tmp/sops.deb


RUN apt-get update && apt-get install -y xorriso && rm -rf /var/lib/apt/lists/*

USER vscode
WORKDIR /workspaces
