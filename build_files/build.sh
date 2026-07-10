#!/bin/bash
set -ouex pipefail

### Install packages

# Bluefin-dx-nvidia already ships with: podman, distrobox, brew, dev tools,
# NVIDIA drivers, gh, jq, python3-pip, openssh-clients.
# We only add what's missing for our agent workflow.

dnf5 install -y \
  python3-virtualenv \
  tmux

# If we need something from COPR in the future:
# dnf5 -y copr enable ublue-os/staging
# dnf5 -y install package
# dnf5 -y copr disable ublue-os/staging

#### Enable System Services

# Podman socket is needed by distrobox and Hermes
systemctl enable podman.socket

# First-boot Hermes container setup
systemctl enable setup-hermes.service

# Orchestra launcher (TUI agent interface)
systemctl enable orchestra-launcher.service

# Recovery mode (Shift at boot → root shell)
systemctl enable orchestra-recovery.service

#### Clean up
dnf5 clean all