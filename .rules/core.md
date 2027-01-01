---
description: "Repository scope, boundaries, G001-G004 governance, and verification gates for Helms-AI/ferro-plugger."
mode: always
priority: 70
---

# Repo Scope: `Helms-AI/ferro-plugger` (Pluggable Microkernel, OS Shells & Architect)

- **Read first:** Runbook & MCP tools in `skills/ferro-plugger/SKILL.md`.
- **Owns:** `@ferro/shell@1` 4-OS WebView + SwiftUI + TUI + Cloudflare Worker + Daemon providers (`providers/`, `templates/`), 9-stage guarded kernel (`src/plugger/`), core OS/AI capability seams (`@ferro/ipc@1`, `@ferro/secret-store@1`, `@ferro/fs-watch@1`, `@ferro/telemetry@1`, `@ferro/llm-transport@1`), and `ferro-architect` CLI + stdio MCP server (`src/architect/`).
- **Excludes:** Do not modify `Helms-AI/ferro` or UI component libraries directly; hand off upstream compiler or UI requests to dedicated repo sessions.
- **Governance invariants (`G001`–`G004`):** Pure Ferro only (`G001`, exempting `templates/cloudflare-worker/`, `.rules/sync.mjs` and the product website in the top-level `site/`), zero `extern fn` outside `providers/` (`G002`), zero cross-OS symbol bleed (`G003`), and SHA-256-verified lockfiles (`G004`).
- **Verification:** `ferro check --json .`, `ferro test .`, `./target/release/ferro-architect governance --json` (`0` violations), `./target/release/ferro-architect verify --json`, and `node .rules/sync.mjs --check`.
