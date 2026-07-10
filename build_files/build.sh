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

# If we need something from COPR in the future:
# dnf5 -y copr enable ublue-os/staging
# dnf5 -y install package
# dnf5 -y copr disable ublue-os/staging

#### Enable System Services

# Podman socket is needed by distrobox and Hermes
systemctl enable podman.socket

# First-boot Hermes container setup
systemctl enable setup-hermes.service

# Orchestra launcher (agent interface via herdr)
systemctl enable orchestra-launcher.service

# Recovery mode (Shift at boot → root shell)
systemctl enable orchestra-recovery.service

#### Clean up
dnf5 clean all