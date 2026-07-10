#!/bin/bash
set -ouex pipefail

### Install packages

# Bluefin-dx-nvidia already ships with: podman, distrobox, brew, dev tools,
# NVIDIA drivers, gh, jq, python3-pip, openssh-clients.
# We only add what's missing for our agent workflow.

dnf5 install -y \
  python3-virtualenv \
  tmux

# Install herdr — agent-native terminal multiplexer
# Single Rust binary from herdr.dev
curl -fsSL https://herdr.dev/install.sh | sh

#### Enable System Services

# Podman socket is needed by distrobox and agents
systemctl enable podman.socket

# First-boot agent container setup
systemctl enable setup-agent.service

# Chaossynergy launcher (agent interface via herdr)
systemctl enable chaossynergy-launcher.service

# Recovery mode (Shift at boot → root shell)
systemctl enable chaossynergy-recovery.service

#### Clean up
dnf5 clean all