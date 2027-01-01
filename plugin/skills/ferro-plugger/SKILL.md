---
name: ferro-plugger
description: Pure-Ferro compile-time DI microkernel, @ferro/shell@1 multi-OS providers, ferro-architect governance CLI, and stdio MCP server workflow.
---

# Ferro Plugger Agent Runbook

`ferro-plugger` is a 100% pure-Ferro, zero-vtable, zero-C compile-time Dependency Injection microkernel and multi-OS WebView/TUI shell provider suite built with `Helms-AI/ferro`.

## Core Invariants
1. **Pure Ferro core (`G001`):** Zero non-Ferro code files anywhere in `src/`, `providers/`, `examples/`, or `tests/`. Official OS host wrappers (`.swift`, `.mjs` in `templates/cloudflare-worker/`, `.cs`, `.kt`, service manifests) are confined strictly under `templates/`. The product website in the top-level `site/` is not product code, so the rule skips it.
2. **Strict FFI Boundary (`G002`):** `extern fn` and `@link_name(...)` declarations belong strictly inside `providers/shell_<os>/provider.ferro` — NEVER inside `examples/` or `src/plugger/`.
3. **Zero Cross-OS Bleed (`G003`):** Each provider compiles only for its active target via `ferro build --plugger <lockfile>`. No macOS ObjC symbols in Linux/Windows/WASM32/TUI builds, and vice versa.
4. **SHA-256 Lockfile Integrity (`G004`):** Every `examples/*/plugger*.lock` binding carries a FIPS 180-4 SHA-256 digest over its provider + kernel sources and a strict `[A-Za-z0-9_.,/+:-]+` `link_flags` allowlist.
5. **Zero-Vtable Generics:** Use concrete named structs/enums + `trait`/`impl` + monomorphized generic functions (`fn f<S: ShellProvider>(...)`).

## Standard Commands

```sh
# 1. Build ferro-architect CLI & MCP binary
mkdir -p target/release
ferro build --plugger src/architect/architect.lock src/architect/main.ferro -o target/release/ferro-architect

# 2. Check & test entire microkernel + 4-OS provider matrix + architect suite
ferro check --json .
ferro test .

# 3. Run AST governance visitor & compact AI contract card
target/release/ferro-architect governance --json
target/release/ferro-architect context macos-arm64 --json
target/release/ferro-architect analyze --json

# 4. Atomic compile-time provider swap + deterministic rollback
target/release/ferro-architect plan --target macos-arm64 --provider shell_tui --json
target/release/ferro-architect switch --target macos-arm64 --provider shell_tui --json
target/release/ferro-architect rollback <receipt_id> --json

# 5. Build & run live OS-agnostic starter app (macOS WKWebView, SwiftUI bridge, or pure-Ferro TUI)
ferro build --plugger examples/hello_shell/plugger.lock examples/hello_shell/main.ferro -o /tmp/hello_mac
/tmp/hello_mac --headless --tck --json

ferro build --plugger examples/hello_shell/plugger.swiftui.lock examples/hello_shell/main.ferro -o target/release/hello_shell_swiftui
swift run --package-path templates/macos-swiftui

ferro build --plugger examples/hello_shell/plugger.daemon.lock examples/hello_shell/main.ferro -o target/release/hello_shell_daemon
target/release/hello_shell_daemon --headless --tck --json

ferro build --target wasm32 --plugger examples/hello_shell/plugger.worker.lock examples/hello_shell/main.ferro -o templates/cloudflare-worker/ferro_worker.wasm

ferro build --target linux-aarch64 --plugger examples/hello_shell/plugger.gtk4.lock examples/hello_shell/main.ferro -o /tmp/hello_gtk4.o

ferro build --plugger examples/hello_shell/plugger.tui.lock examples/hello_shell/main.ferro -o /tmp/hello_tui
printf ':tck\n:html <h1>Hello</h1>\n:q\n' | /tmp/hello_tui

# 6. Cross-compile the exact same app to Linux ELF64, Windows COFF, and WASM32
target/release/ferro-architect matrix --json

# 7. Start stdio JSON-RPC 2.0 MCP server (delegates strictly via CLI subprocesses)
target/release/ferro-architect mcp
```

## MCP Tools Exposed by `ferro-architect mcp`
- `plugger_analyze` — workspace layer & LOC summary
- `plugger_context` — token-budgeted `@ferro/shell@1` contract card for a target
- `plugger_governance` — single-pass `AstGovernanceVisitor` (`G001`–`G004`) with `file:line:col` violations
- `plugger_switch` — atomic provider swap with recomputed FIPS 180-4 SHA-256 & `ReceiptMemento`
- `plugger_rollback` — idempotent byte-exact lockfile restore from a receipt ID
- `plugger_verify` — governance + `ferro check --json --plugger`
- `plugger_tck` — build & run 6-check `@ferro/shell@1` conformance suite
- `plugger_matrix` — cross-build `examples/hello_shell` across all 6 OS/TUI bindings
