<p align="center">
  <img src="assets/orchestra-header.png" alt="Orchestra" width="100%">
</p>

<h1 align="center">Orchestra</h1>
<p align="center">
  <b>The OS is the agent interface.</b><br>
  An agent-native, immutable Linux — purpose-built for human-AI collaboration.
</p>

<p align="center">
  <a href="https://github.com/dark5un/orchestra/actions/workflows/build.yml">
    <img src="https://github.com/dark5un/orchestra/actions/workflows/build.yml/badge.svg" alt="Build">
  </a>
  <a href="https://artifacthub.io/packages/container/orchestra/orchestra">
    <img src="https://img.shields.io/endpoint?url=https://artifacthub.io/badge/repository/orchestra" alt="Artifact Hub">
  </a>
  <a href="LICENSE">
    <img src="https://img.shields.io/badge/license-Apache--2.0-blue" alt="License">
  </a>
</p>

---

## What is Orchestra?

Orchestra is an idea: **the operating system as the agent interface.**

Not "Linux with an AI assistant installed." Not "a CLI tool that talks to an LLM." An entire OS shaped around one purpose — being the substrate that an AI agent lives in and operates through.

The name comes from the metaphor. You are the conductor. The agent is the orchestra — a collection of specialized capabilities (containers, GPUs, kernels, networks) that you direct. The operating system is the concert hall — built to make the performance possible, invisible when everything works, and structurally sound when something fails.

### The philosophy in three principles

**The substrate is sacred and dumb.** The host OS is immutable, atomic, and minimal. It does not install software. It does not run services. It is an appliance that exists only to boot the agent container. If the agent breaks, you delete the container — the host is untouched.

**The agent is disposable.** Hermes runs in a distrobox container with its own home directory, its own tools, its own state. Break it? `distrobox rm hermes && sudo systemctl start setup-hermes`. Fresh agent in 30 seconds. The container is a sandbox you can throw away without consequence.

**Safety by construction, not by policy.** Two independent isolation layers protect the system. bootc provides atomic OS updates and rollback at the kernel level — `bootc rollback` undoes a bad update. The distrobox container isolates the agent at the user level — the agent cannot modify the host filesystem. One layer can fail and the other still holds.

### What it looks like today

Today, Orchestra is a terminal-first prototype. You boot into a full-screen tmux session with Hermes in the main pane. The desktop (GNOME) is behind a keybinding — `Ctrl+B d` detaches you to it if you need raw access. Hold `Shift` during boot for a root shell.

This is not the final UX. It's a validation tool — a way to prove the architecture before we invest in a graphical launcher.

### What it aims to become

A purpose-built operating system appliance that:

- **Boots into the agent.** The first thing you see is a conversation, not a desktop. The OS is invisible.
- **Is project-first, not session-first.** You open a project, not a blank chat. The agent loads the project's conventions, toolchain, and context automatically.
- **Is auditable by construction.** Every tool call, every file change, every decision is recorded and versioned. Memory is traceable to its source.
- **Is yours, not ours.** You control the signing keys. You control the image. You control what the agent can access. No telemetry, no defaults you can't override.
- **Gets out of your way.** Updates are atomic, rollbacks are instant, configuration is containerized. The OS is a solved problem, not a daily tax.

---

## Quick Start

```bash
# Build the container image locally
just build

# Build a QCOW2 disk image for VM testing
just build-qcow2

# Run in a browser-based QEMU VM
just run-vm-qcow2
```

Or deploy directly from the registry:

```bash
sudo bootc switch ghcr.io/dark5un/orchestra:latest
sudo systemctl reboot
```

---

## Architecture

```
┌─────────────────────────────────┐
│  bootc host (bluefin-dx-nvidia) │ ← Immutable, atomic updates, rollback
│  ┌───────────────────────────┐  │
│  │  Distrobox: hermes        │  │ ← Disposable agent runtime
│  │  - Hermes agent           │  │
│  │  - Toolchain (podman, gh) │  │
│  │  - /var/lib/hermes        │  │ ← Persisted, versioned state
│  └───────────────────────────┘  │
│  ┌───────────────────────────┐  │
│  │  TUI Launcher (tmux)      │  │ ← Fullscreen agent interface
│  │  Ctrl+B r = recovery      │  │
│  │  Ctrl+B d = GNOME desktop │  │
│  └───────────────────────────┘  │
│  ┌───────────────────────────┐  │
│  │  Recovery (Shift at boot) │  │ ← Emergency root shell
│  └───────────────────────────┘  │
└─────────────────────────────────┘
```

**Service boot order:**

1. `orchestra-recovery.service` — 3-second Shift key check → root shell
2. `setup-hermes.service` — first boot only, creates Hermes distrobox
3. `orchestra-launcher.service` — auto-starts tmux with Hermes

---

## What's Inside

| Component | What it does |
|-----------|-------------|
| **Base image** | `bluefin-dx-nvidia:stable` — Bluefin DX with NVIDIA drivers |
| **Hermes agent** | Runs in a distrobox container, spawned on first boot |
| **TUI launcher** | Full-screen tmux session — `orchestra` command |
| **Recovery mode** | Hold Shift at boot for a root shell |
| **Systemd services** | Three units: setup, launcher, recovery |
| **Signing** | cosign-signed images with SBOM generation |
| **Auto-updates** | Renovate bot + daily CI builds |

---

## Repository Structure

```
orchestra/
├── Containerfile               # Image build definition
├── Justfile                    # Local dev commands
├── build_files/
│   └── build.sh                # Build-time package install + service enable
├── system_files/
│   └── usr/
│       ├── bin/orchestra       # TUI launcher
│       └── lib/systemd/system/ # 3 systemd services
│         └── hermes/           # Setup + recovery scripts
├── disk_config/                # bootc-image-builder config
├── docs/
│   ├── adr/ADR-001.md          # Architecture decisions
│   └── architecture-and-build-guide.md  # Full guide
└── .github/workflows/          # CI pipelines
```

See [docs/architecture-and-build-guide.md](docs/architecture-and-build-guide.md) for the exhaustive guide.

---

## Status

Early prototype. Boots, launches Hermes, survives reboot. No releases or guarantees yet. The design is captured in Architecture Decision Records ([ADR-001](docs/adr/ADR-001-architecture-decisions.md)).

---

## Principles

- **Simple and graspable.** Understandable without trusting intelligence you can't inspect.
- **One chokepoint.** Connections, permissions, and provenance pass through a single broker.
- **The substrate is sacred and dumb.** The hard safety controls live below the agent, out of its reach.
- **Auditable by construction.** Memory and agent decisions are versioned and traceable to their source.

---

## License

Apache 2.0