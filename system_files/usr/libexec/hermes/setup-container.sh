#!/bin/bash
# Orchestra — First-boot Hermes container setup
# Creates the distrobox container that runs the agent.
# The container is disposable: rm it and re-run this script to start fresh.
set -euo pipefail

HERMES_HOME="/var/lib/hermes"
DISTROBOX_NAME="hermes"
LOG="/var/log/orchestra-setup.log"

echo "[orchestra] Starting Hermes container setup..." | tee -a "$LOG"

# Create the Hermes home directory
mkdir -p "$HERMES_HOME"

# Ensure podman socket is running
systemctl start podman.socket

# Pull the official Hermes image
echo "[orchestra] Pulling Hermes image..." | tee -a "$LOG"
podman pull ghcr.io/nousresearch/hermes:latest 2>&1 | tee -a "$LOG"

# Create the distrobox container with privileged access
# so Hermes can drive Docker, podman, and other tools
echo "[orchestra] Creating distrobox container..." | tee -a "$LOG"
if distrobox list 2>/dev/null | grep -q "$DISTROBOX_NAME"; then
    echo "[orchestra] Container '$DISTROBOX_NAME' already exists, skipping." | tee -a "$LOG"
else
    distrobox create \
        --name "$DISTROBOX_NAME" \
        --image ghcr.io/nousresearch/hermes:latest \
        --home "$HERMES_HOME" \
        --additional-flags "--privileged" \
        2>&1 | tee -a "$LOG"
fi

echo "[orchestra] Hermes container setup complete." | tee -a "$LOG"
echo "[orchestra] Enter it with: distrobox enter hermes" | tee -a "$LOG"