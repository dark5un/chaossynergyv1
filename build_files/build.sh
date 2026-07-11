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
# Pinned to a specific release for reproducible builds.
# Installed to /usr/bin (not /usr/local/bin) because this is an immutable
# bootc image — /usr is the versioned, immutable OS filesystem.
# /usr/local is symlinked to /var/usrlocal (mutable runtime space)
# and should NOT be populated at build time per bootc best practices.
curl -fsSL --retry 3 -o /tmp/herdr \
  https://github.com/ogulcancelik/herdr/releases/download/v0.7.3/herdr-linux-x86_64
mkdir -p /usr/bin
install -m 0755 /tmp/herdr /usr/bin/herdr
rm -f /tmp/herdr

#### Enable System Services

# Podman socket is needed by distrobox and agents
systemctl enable podman.socket

# First-boot agent container setup
systemctl enable setup-agent.service

# Chaossynergy launcher (GNOME autostart — runs herdr in a terminal)
# Disabled as systemd service: herdr is a TUI app that needs a
# terminal, so it's launched via /etc/xdg/autostart/chaossynergy.desktop
# instead. The service file remains in the image for manual use.
# systemctl enable chaossynergy-launcher.service

# Recovery mode (Shift at boot → root shell)
systemctl enable chaossynergy-recovery.service

#### Clean up
dnf5 clean all