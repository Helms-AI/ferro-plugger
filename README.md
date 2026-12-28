# Ferro Plugger

A **100% pure-Ferro**, zero-C, zero-vtable compile-time Dependency Injection microkernel, 4-OS native WebView + TUI shell provider matrix (`@ferro/shell@1`), and `ferro-architect` AI governance CLI + stdio MCP server.

## Architecture

- **Microkernel (`src/plugger/`):**
  - `model.ferro` — `CorrelationId`, `SemVer` (`.cmp()`/`std.Ordering`), EIP Canonical Data Model & Envelope Wrapper sealed with FIPS 180-4 SHA-256.
  - `lockfile.ferro` — Fail-closed `schema_version: 1` `plugger.lock` parser, safe `link_flags` allowlist, SHA-256 integrity verifier, and canonical JSON renderer.
  - `contracts/shell.ferro` — `@ferro/shell@1` SPI contract (`ShellProvider` trait + compile-time Abstract Factory `platform_create_shell() -> PlatformShell`).
  - `pipeline.ferro` — GoF Chain of Responsibility (`GuardChain`, `RedactorChain`), EIP 9-stage monomorphized Pipes-and-Filters (`run_guarded_pipeline`), `RingAuditTap` (Wire Tap), `VecDeadLetterSink` (DLQ), `ShellEventBus` (Pub-Sub), and BLAKE3 `IdempotentReceiver`.
  - `decorators.ferro` — Zero-vtable `TracingDecorator`, `MetricsDecorator`, `CircuitBreakerDecorator`, and BLAKE3 `MemoizeDecorator`.
  - `container.ferro` — GoF fail-closed `PluggerKernelBuilder`, 6-tier DI `PluggerContainer`, and EIP `ContractRouter`.
  - `tck.ferro` — Executable 6-check `@ferro/shell@1` TCK (`run_shell_tck<S: ShellProvider>`).
- **5 Zero-C Providers (`providers/`):**
  - `shell_macos_wkwebview` — Native ARM64 `objc_msgSend` (`Cocoa` + `WebKit`, live `WKWebView` & `NSWindow`, ~67 KB binary).
  - `shell_linux_webkitgtk` — Native ELF64 `GTK3` + `WebKitGTK` (`linux-x86_64` & `linux-aarch64`).
  - `shell_windows_webview2` — Native `x86_64-pc-windows-msvc` COFF Win32 + `WebView2` (zero POSIX imports).
  - `shell_web_wasm32` — Freestanding WASM32 DOM provider + zero-dep `host.html` (`WebAssembly.validate() == true`).
  - `shell_tui` — Pure-Ferro 24-bit ANSI terminal shell (`Stdio.read_line()` interactive `:tck`/`:html`/`:q`).
- **OS-Agnostic Starter App (`examples/hello_shell/`):**
  - Single 94-LOC `main.ferro` with zero `extern fn` and zero OS conditionals — swaps between macOS WKWebView, Linux WebKitGTK, Windows WebView2, WASM32, and TUI solely via `--plugger <lock>`.
- **Governance CLI & MCP Server (`src/architect/`):**
  - `ferro-architect` native binary providing `analyze`, `context`, `governance` (`G001`–`G004`), `design`, `plan`, `switch`, `apply`, `rollback` (SHA-256 `ReceiptMemento` + idempotent undo), `verify`, `tck`, `matrix`, and `mcp` (stdio JSON-RPC 2.0 strictly delegating `MCP -> CLI`).

## Quick Start

```sh
# Build ferro-architect
mkdir -p target/release
ferro build --plugger src/architect/architect.lock src/architect/main.ferro -o target/release/ferro-architect

# Run full test suite (microkernel + 4-OS matrix + governance + MCP)
ferro test .

# Run governance & verify across targets
target/release/ferro-architect governance --json
target/release/ferro-architect matrix --json
```
