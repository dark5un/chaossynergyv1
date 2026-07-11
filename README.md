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

### The philosophy

**The substrate is sacred and dumb.** The host OS is immutable, atomic, and minimal. It does not install software. It does not run services. It boots, launches the agent container, and gets out of the way.

**The agent is disposable.** The AI agent — plus its browser, password store, and toolchain — all live in a distrobox container. Break it? `distrobox rm agent && sudo systemctl start setup-agent`. Fresh runtime in 30 seconds. The host is untouched.

**Safety by construction, not by policy.** bootc provides atomic updates and rollback. The container isolates the agent. One layer fails, the other holds.

### The experience

```
Boot → GNOME (dock hidden) → fullscreen terminal → herdr → distrobox enter agent → Hermes
                                                                      │
                                                           ┌──────────┴──────────┐
                                                           │ Chromium (exported) │
                                                           │  ─ Browser MCP ext  │
                                                           │  ─ Browserpass ext   │
                                                           └─────────────────────┘
```

Two windows. A browser. An agent. Connected at the protocol level.

- **Chromium** runs inside the distrobox but appears in the host launcher via `distrobox-export`. It has two Chrome extensions force-installed: **Browser MCP** (Hermes controls the browser) and **Browserpass** (the browser reads `pass` passwords).
- **Hermes** runs inside the distrobox with its own Node.js runtime. The Browser MCP server (`npx @browsermcp/mcp`) connects Hermes to the Chromium extension via WebSocket.
- **pass** stores passwords and API keys in a GPG-encrypted `~/.password-store`. Hermes reads API keys with `pass show hermes/openrouter`. The browser reads website passwords via browserpass.

Tile them with `Super+Left` / `Super+Right`. The OS stays invisible.

---

## Components

| Layer | Location | Contents |
|-------|----------|----------|
| **Host OS** | `ghcr.io/dark5un/chaossynergy` | Bluefin DX NVIDIA + herdr + systemd services |
| **Agent container** | `ghcr.io/dark5un/chaossynergy-agent` | Fedora 43 + Chromium, Node.js, pass, Hermes, browserpass-native |
| **Hermes config** | `~/.hermes/config.yaml` | Shared host/container — Browser MCP wired by user-setup |
| **Password store** | `~/.password-store/` | GPG-encrypted — shared between Hermes and browserpass |

### Host image stays minimal

```
Bluefin DX NVIDIA
├── herdr (TUI multiplexer)
├── systemd services (setup-agent, recovery)
└── GNOME autostart → fullscreen terminal
```

No browsers. No Node.js. No pass. Just what's needed to boot and launch the container.

### Agent container has everything

```
Fedora 43
├── Chromium (exported to host via distrobox-export)
│   ├── Browser MCP extension (force-installed)
│   └── Browserpass extension (force-installed)
├── Node.js / npm (for npx @browsermcp/mcp)
├── Hermes (official install script)
├── pass + browserpass-native (native messaging host)
└── Chrome policies (extension management)
```

---

## Quick Start

```bash
# Build the OS container image locally
just build

# Build a QCOW2 disk image for VM testing
just build-qcow2

# Build an Anaconda ISO for installation
just build-iso

# Run in a browser-based QEMU VM
just run-vm-qcow2
```

Or deploy directly from the registry:

```bash
sudo bootc switch ghcr.io/dark5un/chaossynergy:latest
sudo systemctl reboot
```

### First boot flow

1. **systemd** creates the agent distrobox from `ghcr.io/dark5un/chaossynergy-agent`
2. **GNOME** autostarts a fullscreen terminal running herdr
3. **user-setup.sh** runs once: exports Chromium, wires Browser MCP into Hermes config, hides the GNOME dock
4. Inside herdr, press `n` → type `distrobox enter agent` → Hermes is ready
5. Launch Chromium from the GNOME app grid — it runs inside the container but looks native
6. Click "Connect" in the Browser MCP extension to link Hermes to your browser tab

---

## Architecture

```
┌───────────────────────────────────────────────────────────┐
│  bootc host (bluefin-dx-nvidia) — immutable, minimal      │
│                                                            │
│  ┌─────────────────────────────────────────────────────┐  │
│  │  herdr (fullscreen terminal, GNOME autostart)       │  │
│  │  Press n → distrobox enter agent → Hermes           │  │
│  └─────────────────────────────────────────────────────┘  │
│                                                            │
│  ┌─────────────────────────────────────────────────────┐  │
│  │  Distrobox: agent (ghcr.io/dark5un/chaossynergy-agent│  │
│  │  Fedora 43, disposable, shared home)                 │  │
│  │                                                      │  │
│  │  Hermes ◄──► npx @browsermcp/mcp ──WebSocket──►     │  │
│  │  ┌──────────────────────────────────────────────┐   │  │
│  │  │  Chromium (exported to host launcher)        │   │  │
│  │  │  ├─ Browser MCP extension (browser control)  │   │  │
│  │  │  └─ Browserpass extension (password fill)    │   │  │
│  │  └──────────────────────────────────────────────┘   │  │
│  │                                                      │  │
│  │  ~/.password-store/ ← browserpass-native ← browserpass│  │
│  │  (GPG encrypted, shared home)                       │  │
│  └─────────────────────────────────────────────────────┘  │
│                                                            │
│  ┌─────────────────────────────────────────────────────┐  │
│  │  Recovery (Shift at boot → root shell)              │  │
│  └─────────────────────────────────────────────────────┘  │
└───────────────────────────────────────────────────────────┘
```

---

## ADRs

| # | Title | Status |
|---|-------|--------|
| 001 | [Architecture Decisions](docs/adr/ADR-001-architecture-decisions.md) | Accepted |
| 002 | [herdr Terminal Multiplexer](docs/adr/ADR-002-herdr-multiplexer.md) | Accepted |
| 003 | [Shared Home Directory](docs/adr/ADR-003-shared-home-directory.md) | Accepted |
| 004 | [Multi-Agent Architecture](docs/adr/ADR-004-multi-agent-architecture.md) | Accepted |
| 005 | [Minimal Host / Container-First](docs/adr/ADR-005-minimal-host-container-first.md) | Accepted |
| 006 | [Browser MCP Integration](docs/adr/ADR-006-browser-mcp-integration.md) | Accepted |
| 007 | [pass Secrets Management](docs/adr/ADR-007-pass-secrets-management.md) | Accepted |
| 008 | [Desktop Experience](docs/adr/ADR-008-desktop-experience.md) | Accepted |

---

## Repository

`github.com/dark5un/chaossynergy`

See [docs/architecture-and-build-guide.md](docs/architecture-and-build-guide.md) for the exhaustive guide.

---

## Status

Early prototype. ISO builds in CI. Boots, launches the agent, connects browser and Hermes via MCP. No releases or guarantees yet.

---

## License

Apache 2.0

---

## Built with

Chaossynergy stands on the shoulders of giants. Thanks to:

- **[Universal Blue](https://universal-blue.org/)** — the bootc-based image ecosystem that makes custom OS images practical. Bluefin, Bazzite, and the entire uBlue project are the foundation this OS is built on. The image-template pattern, the CI workflows, and the community around bootc containers are what made this possible.
- **[Hermes Agent](https://hermes-agent.nousresearch.com/)** — the open-source AI agent framework by Nous Research that powers the agent runtime. Skills, memory, MCP integration, and multi-platform gateway are the core of the agent experience.
- **[herdr](https://herdr.dev/)** — the agent-native terminal multiplexer that detects agent state and provides a TUI for the agent runtime.
- **[bootc](https://github.com/containers/bootc)** — the bootable container technology that makes atomic OS updates and rollback practical.
- **[distrobox](https://distrobox.it/)** — the container wrapper that makes the disposable agent runtime pattern work seamlessly.
- **[Browser MCP](https://browsermcp.io/)** — the Chrome extension and MCP server that connects AI agents to the browser.
- **[browserpass](https://github.com/browserpass/browserpass-extension)** — the browser extension for the pass password store.
- **[pass](https://www.passwordstore.org/)** — the standard Unix password manager.
- **[Chromium](https://www.chromium.org/)** — the open-source browser that powers the Chaossynergy agent interface.