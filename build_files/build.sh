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
  --setopt=repo.negativo17.enabled=0 \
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
# NOTE: Not enabled as a system service. The chaossynergy launcher
# runs setup-container.sh directly as the user, creating the container
# in the user's podman namespace (required for distrobox enter).
# The service file remains for manual troubleshooting with sudo.
# systemctl enable setup-agent.service

# Chaossynergy launcher (GNOME autostart — runs herdr in a terminal)
# The launcher service is disabled because herdr is a TUI app that needs
# a terminal. It's launched via /etc/xdg/autostart/chaossynergy.desktop.
# The service file remains in the image for manual use.
# systemctl enable chaossynergy-launcher.service

# Recovery mode (Shift at boot → root shell)
systemctl enable chaossynergy-recovery.service

#### Branding

# Set OS identity — write to /etc for user-facing tools, leave /usr/lib
# for bootc-image-builder (needs ID=fedora to find distro definitions).
# /etc/os-release overrides /usr/lib/os-release for hostnamectl, etc.
cat > /etc/os-release << 'EOF'
PRETTY_NAME="Chaossynergy (based on Bluefin)"
NAME="Chaossynergy"
ID=bluefin
VERSION_ID=42
VERSION_CODENAME=chaossynergy
ID_LIKE="fedora centos rhel"
VARIANT="Agent Edition"
VARIANT_ID=agent
HOME_URL="https://chaossynergy.dev"
DOCUMENTATION_URL="https://github.com/dark5un/chaossynergy"
SUPPORT_URL="https://github.com/dark5un/chaossynergy"
BUG_REPORT_URL="https://github.com/dark5un/chaossynergy/issues"
LOGO=chaossynergy
EOF

# Set default wallpaper via dconf profile (applied at user creation)
cat > /usr/share/glib-2.0/schemas/80_chaossynergy-wallpaper.gschema.override << 'EOF'
[org.gnome.desktop.background]
picture-uri='file:///usr/share/backgrounds/chaossynergy/chaossynergy-wallpaper.png'
picture-uri-dark='file:///usr/share/backgrounds/chaossynergy/chaossynergy-wallpaper.png'
picture-options='zoom'
primary-color='#050508'
secondary-color='#050508'

[org.gnome.desktop.screensaver]
picture-uri='file:///usr/share/backgrounds/chaossynergy/chaossynergy-wallpaper.png'
EOF
glib-compile-schemas /usr/share/glib-2.0/schemas/

# Set system icon
mkdir -p /usr/share/pixmaps
cp /usr/share/icons/hicolor/scalable/apps/chaossynergy.svg /usr/share/pixmaps/chaossynergy.svg || true

#### Clean up
dnf5 clean all