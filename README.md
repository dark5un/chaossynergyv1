<p align="center">
  <img src="assets/chaossynergy-header.png" alt="Chaossynergy" width="100%">
</p>

<h1 align="center">Chaossynergy</h1>
<p align="center">
  <b>The OS is the agent interface.</b><br>
  An agent-native, immutable Linux — purpose-built for human-AI collaboration.
</p>

<p align="center">
  <a href="https://github.com/dark5un/chaossynergy/actions/workflows/build.yml">
    <img src="https://github.com/dark5un/chaossynergy/actions/workflows/build.yml/badge.svg" alt="Build">
  </a>
  <a href="LICENSE">
    <img src="https://img.shields.io/badge/license-Apache--2.0-blue" alt="License">
  </a>
</p>

<p align="center">
  <a href="https://chaossynergy.dev">chaossynergy.dev</a>
</p>

---

## What is Chaossynergy?

Chaossynergy is an idea: **the operating system as the agent interface.**

Not "Linux with an AI assistant installed." Not "a CLI tool that talks to an LLM." An entire OS shaped around one purpose — being the substrate that an AI agent lives in and operates through.

The name is an contradiction made real. **Chaos** — the unpredictable, emergent behaviour of multiple agents, containers, and runtimes working in parallel. **Synergy** — the whole working together as one system, directed by a single conductor. The OS is the chaotic substrate. The agent is the synergy.

### The philosophy in three principles

**The substrate is sacred and dumb.** The host OS is immutable, atomic, and minimal. It does not install software. It does not run services. It is an appliance that exists only to boot the agent container. If the agent breaks, you delete the container. The host is untouched.

**The agent is disposable.** The AI agent runs in a distrobox container with its own state, its own tools, its own context. Break it? `distrobox rm agent && sudo systemctl start setup-agent`. Fresh runtime in 30 seconds. The container is a sandbox you can throw away without consequence.

**Safety by construction, not by policy.** Two independent isolation layers protect the system. bootc provides atomic OS updates and rollback at the kernel level. The distrobox container isolates the agent at the user level. One layer can fail and the other still holds.

### What it looks like today

Today, Chaossynergy is a terminal-first prototype. You boot into [herdr](https://herdr.dev), an agent-native terminal multiplexer that detects running agents and shows their state. The desktop (GNOME) is behind a keybinding. Hold Shift during boot for a root shell.

This is not the final UX. It is a validation tool — a way to prove the architecture before we invest in a graphical launcher.

### What it aims to become

A purpose-built operating system appliance that:

- **Boots into the agent.** The first thing you see is a conversation, not a desktop. The OS is invisible.
- **Is project-first, not session-first.** You open a project, not a blank chat. The agent loads the project's conventions, toolchain, and context automatically.
- **Is auditable by construction.** Every tool call, every file change, every decision is recorded and versioned.
- **Is yours, not ours.** You control the signing keys. You control the image. No telemetry.
- **Gets out of your way.** Updates are atomic, rollbacks are instant, configuration is containerized.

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
sudo bootc switch ghcr.io/dark5un/chaossynergy:latest
sudo systemctl reboot
```

---

## Architecture

```
┌─────────────────────────────────┐
│  bootc host (bluefin-dx-nvidia) │ ← Immutable, atomic updates, rollback
│  ┌───────────────────────────┐  │
│  │  Distrobox: agent         │  │ ← Disposable agent runtime
│  │  - Hermes agent           │  │
│  │  - Toolchain (podman, gh) │  │
│  │  - Shared home directory  │  │ ← Same as user's home
│  └───────────────────────────┘  │
│  ┌───────────────────────────┐  │
│  │  herdr multiplexer        │  │ ← Agent-native terminal UI
│  │  Auto-detects agent state │  │
│  │  Socket API for agents    │  │
│  └───────────────────────────┘  │
│  ┌───────────────────────────┐  │
│  │  Recovery (Shift at boot) │  │ ← Emergency root shell
│  └───────────────────────────┘  │
└─────────────────────────────────┘
```

---

## Repository

`github.com/dark5un/chaossynergy`

See [docs/architecture-and-build-guide.md](docs/architecture-and-build-guide.md) for the exhaustive guide.

---

## Status

Early prototype. Boots, launches the agent, survives reboot. No releases or guarantees yet.

---

## License

Apache 2.0