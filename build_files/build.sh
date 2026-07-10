#!/bin/bash
set -ouex pipefail

### Install packages

# Bluefin-dx-nvidia already ships with: podman, distrobox, brew, dev tools, NVIDIA drivers
# We add extras that the agent needs and that our workflow depends on.

dnf5 install -y \
  gh \
  jq \
  python3-pip \
  python3-venv \
  openssh-clients

# Install ublue-os staging repo for additional tools if needed
# dnf5 -y copr enable ublue-os/staging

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