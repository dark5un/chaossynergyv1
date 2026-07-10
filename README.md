# Orchestra

An experiment in an agentic, native-first personal OS.

The host is an immutable, image-based Linux ([bootc](https://github.com/bootc-dev/bootc) / [Universal Blue](https://universal-blue.org/)). Everything of substance runs in native containers above it — including the agent that drives the system. The host is sacred and dumb; the agent lives in a disposable distrobox container.

This repository builds the bootc image. It began from the Universal Blue `image-template`; the original build, signing, and disk-image instructions are kept in [docs/bootc-template-guide.md](docs/bootc-template-guide.md).

## Quick Start

```bash
# Build the container image locally
just build

# Build a QCOW2 disk image for VM testing
just build-qcow2

# Run in a browser-based QEMU VM
just run-vm-qcow2
```

## What's Inside

- **Base:** `ghcr.io/ublue-os/bluefin-dx-nvidia:stable` — Bluefin DX with NVIDIA drivers pre-baked
- **Launcher:** `/usr/bin/orchestra` — TUI that starts Hermes in tmux on boot
- **Recovery:** Hold Shift at boot → root shell
- **Agent setup:** First-boot systemd service creates the Hermes distrobox container
- **Signing:** cosign-signed images, SBOM generation

## Architecture

```
┌─────────────────────────────────┐
│  bootc host (bluefin-dx-nvidia) │ ← Immutable, atomic updates
│  ┌───────────────────────────┐  │
│  │  Distrobox: hermes        │  │ ← Disposable agent runtime
│  │  - Hermes                 │  │
│  │  - Toolchain              │  │
│  │  - /var/lib/hermes        │  │ ← Persisted state
│  └───────────────────────────┘  │
│  ┌───────────────────────────┐  │
│  │  TUI Launcher (tmux)      │  │ ← Fullscreen agent interface
│  └───────────────────────────┘  │
│  ┌───────────────────────────┐  │
│  │  Recovery (Shift at boot) │  │ ← Emergency escape hatch
│  └───────────────────────────┘  │
└─────────────────────────────────┘
```

## Status

Early prototype. No releases or guarantees yet.

## Principles

- **Simple and graspable.** Understandable without trusting intelligence you can't inspect.
- **One chokepoint.** Connections, permissions, and provenance pass through a single broker.
- **The substrate is sacred and dumb.** The hard safety controls live below the agent, out of its reach.
- **Auditable by construction.** Memory and agent decisions are versioned and traceable to their source.

## Building

See [docs/bootc-template-guide.md](docs/bootc-template-guide.md) for the full bootc template guide.