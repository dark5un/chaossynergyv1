# super-bassoon

An experiment in an agentic, native-first personal OS.

The host is an immutable, image-based Linux ([bootc](https://github.com/bootc-dev/bootc) / Universal Blue). Everything of substance runs in native containers above it — including the agent that drives the system. Software is generated on demand rather than installed; memory and generated apps persist and are versioned.

This repository builds the image. It began from the Universal Blue `image-template`; the original build, signing, and disk-image instructions are kept in [docs/bootc-template-guide.md](docs/bootc-template-guide.md).

## Status

Early and directional. The design is captured as Architecture Decision Records; nothing is locked. No releases or guarantees yet.

## Principles

- **Simple and graspable.** Understandable without trusting intelligence you can't inspect.
- **One chokepoint.** Connections, permissions, and provenance pass through a single broker.
- **The substrate is sacred and dumb.** The hard safety controls live below the agent, out of its reach.
- **Auditable by construction.** Memory and agent decisions are versioned and traceable to their source.

## Building

See [docs/bootc-template-guide.md](docs/bootc-template-guide.md).
