#!/bin/bash
set -ouex pipefail

### Install packages
#
# The host image stays minimal — everything else runs inside the
# agent distrobox container (Chromium, Node.js, pass, Hermes).
# Bluefin-dx-nvidia already ships with: podman, distrobox, brew,
# gh, jq, python3-pip, openssh-clients, and developer tooling.
#
# We only add what's essential for the host launcher experience.

# Python virtualenv for any host-side scripting
dnf5 install -y \
  python3-virtualenv \
  && dnf5 clean all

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
# The launcher service is disabled because herdr is a TUI app that needs
# a terminal. It's launched via /etc/xdg/autostart/chaossynergy.desktop.
# The service file remains in the image for manual use.
# systemctl enable chaossynergy-launcher.service

# Recovery mode (Shift at boot → root shell)
systemctl enable chaossynergy-recovery.service

#### Clean up
dnf5 clean all