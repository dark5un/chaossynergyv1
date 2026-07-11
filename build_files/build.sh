#!/bin/bash
set -ouex pipefail

### Install packages

# Bluefin-dx-nvidia already ships with: podman, distrobox, brew, dev tools,
# NVIDIA drivers, gh, jq, python3-pip, openssh-clients.
# We only add what's missing for our agent workflow.

dnf5 install -y \
  python3-virtualenv \
  tmux

# Install herdr v0.7.3 — agent-native terminal multiplexer
# Pinned to a specific release for reproducible builds
curl -fsSL --retry 3 -o /tmp/herdr \
  https://github.com/ogulcancelik/herdr/releases/download/v0.7.3/herdr-linux-x86_64
# Bluefin symlinks /usr/local -> /var/usrlocal for mutability;
# resolve the actual target before creating the directory
HERDR_TARGET=$(readlink /usr/local 2>/dev/null || echo /usr/local)
mkdir -p "$HERDR_TARGET/bin"
install -m 0755 /tmp/herdr "$HERDR_TARGET/bin/herdr"
rm -f /tmp/herdr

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