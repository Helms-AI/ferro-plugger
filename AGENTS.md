# Ferro Plugger — Agent Guide

Pure-Ferro, zero-C, zero-vtable compile-time DI microkernel (`src/plugger/` + shared `src/plugger/layers/`), 9 swappable `@ferro/shell@1` providers (`providers/`), official OS host templates (`templates/{macos-swiftui,cloudflare-worker,daemon-service,windows-winui3,ios-swiftui,android-compose}`), OS-agnostic starter app (`examples/hello_shell/`), and `ferro-architect` governance CLI + stdio MCP server (`src/architect/`).

## Read First
- Runbook & MCP tools: [skills/ferro-plugger/SKILL.md](skills/ferro-plugger/SKILL.md)

## Hard Invariants
- **Pure Ferro only (`G001`):** Zero `.c`, `.h`, `.rs`, `.py`, `.sh`, `.js`, or `.ts` files in the repository.
- **No `extern fn` outside `providers/` (`G002`):** App code (`examples/`) and core microkernel (`src/plugger/`) MUST remain 100% FFI-free and OS-agnostic.
- **No cross-OS symbol bleed (`G003`):** Never reference macOS ObjC, Linux WebKitGTK, Windows WebView2, or WASM32 DOM symbols outside their owning provider directory.
- **SHA-256 lockfiles (`G004`):** Any edit to `src/plugger/` or `providers/` requires updating SHA-256 digests in `examples/hello_shell/plugger*.lock` and re-verifying with `ferro-architect governance --json`.
- **Concrete structs + monomorphized generic functions:** Use concrete named structs/enums + `trait`/`impl` + generic functions (`fn f<S: ShellProvider>(...)`).

## Verification Gate
```sh
mkdir -p target/release
ferro build --plugger src/architect/architect.lock src/architect/main.ferro -o target/release/ferro-architect
ferro check --json .
ferro test .
target/release/ferro-architect governance --json
target/release/ferro-architect verify --json
```
