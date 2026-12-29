# Ferro Plugger

A **100% pure-Ferro**, zero-C, zero-vtable compile-time Dependency Injection microkernel, 4-OS native WebView + TUI shell provider matrix (`@ferro/shell@1`), and `ferro-architect` AI governance CLI + stdio MCP server.

## Architecture

- **Microkernel (`src/plugger/`):**
  - `model.ferro` — `CorrelationId`, `SemVer` (`.cmp()`/`std.Ordering`), Canonical Data Model & Envelope Wrapper sealed with FIPS 180-4 SHA-256.
  - `lockfile.ferro` — Fail-closed `schema_version: 1` `plugger.lock` parser, safe `link_flags` allowlist, SHA-256 integrity verifier, and canonical JSON renderer.
  - `contracts/shell.ferro` — `@ferro/shell@1` SPI contract (`ShellProvider` trait + compile-time Abstract Factory `platform_create_shell() -> PlatformShell`).
  - `pipeline.ferro` — Chain of Responsibility (`GuardChain`, `RedactorChain`), 9-stage monomorphized Pipes and Filters (`run_guarded_pipeline`), `RingAuditTap` (Wire Tap), `VecDeadLetterSink` (Dead Letter Channel), `ShellEventBus` (Publish-Subscribe Channel), and BLAKE3 `IdempotentReceiver`.
  - `decorators.ferro` — Zero-vtable `TracingDecorator`, `MetricsDecorator`, `CircuitBreakerDecorator`, and BLAKE3 `MemoizeDecorator`.
  - `container.ferro` — Fail-closed `PluggerKernelBuilder`, 6-tier DI `PluggerContainer`, and Content-Based `ContractRouter`.
  - `tck.ferro` — Executable 6-check `@ferro/shell@1` TCK (`run_shell_tck<S: ShellProvider>`).
- **Shared Pluggable Layers (`src/plugger/layers/`):**
  - `posix_host.ferro` — shared `platform_write_out`, `platform_has_flag`, `strip_html_tags`, and `plug_json_esc` reused across all native OS providers (zero duplication).
  - `stdio_ndjson.ferro` — canonical typed NDJSON host-bridge wire protocol (`NdjsonBridgeCmd`, `ndjson_parse_cmd`, `ndjson_emit_*`, `ndjson_run_loop<S: ShellProvider>`) shared by macOS SwiftUI, Windows WinUI 3, iOS SwiftUI, and Android Compose templates.
  - `service_host.ferro` — freestanding `/health`, `/capabilities`, `/tck`, and 9-stage guarded `/render` route dispatcher reused by both `shell_daemon_service` (native) and `shell_cloudflare_worker` (WASM32).
- **9 Zero-C Providers (`providers/`):**
  - `shell_macos_wkwebview` — Native ARM64 `objc_msgSend` (`Cocoa` + `WebKit`, live `WKWebView` & `NSWindow`, ~67 KB binary).
  - `shell_macos_swiftui` — Pure-Ferro stdio NDJSON bridge provider (`link_flags: []`, zero FFI) pairing with `templates/macos-swiftui/`.
  - `shell_linux_webkitgtk` — Native ELF64 `GTK3` + `WebKitGTK` (`linux-x86_64` & `linux-aarch64`).
  - `shell_linux_gtk4_wayland` — Native ELF64 `GTK4` + `WebKitGTK 6.0` Wayland provider (`-lgtk-4 -lwebkitgtk-6.0`).
  - `shell_windows_webview2` — Native `x86_64-pc-windows-msvc` COFF Win32 + `WebView2` (zero POSIX imports).
  - `shell_web_wasm32` — Freestanding WASM32 DOM provider + zero-dep `host.html` (`WebAssembly.validate() == true`).
  - `shell_cloudflare_worker` — Freestanding WASM32 Cloudflare Worker edge provider reusing `service_host` (`<= 35 KB` code+init_data).
  - `shell_daemon_service` — Pure-Ferro headless service / daemon provider reusing `posix_host` + `service_host`.
  - `shell_tui` — Pure-Ferro 24-bit ANSI terminal shell (`Stdio.read_line()` interactive `:tck`/`:html`/`:q`).
- **Official OS Host Templates (`templates/`):**
  - `templates/macos-swiftui/` — Zero-dependency Swift 6 / macOS 14+ SwiftPM app (`NavigationSplitView` + `WKWebView` + `.toolbar`).
  - `templates/cloudflare-worker/` — `wrangler.toml` + zero-dep ESM `src/worker.mjs` executing the compiled Ferro WASM32 module for `/health`, `/tck`, `/render`.
  - `templates/daemon-service/` — Official service manifests for macOS `launchd` (`.plist`), Linux `systemd` (`.service`), and Windows service XML.
  - `templates/windows-winui3/` — Windows 11 WinUI 3 / WebView2 C# host speaking `stdio_ndjson`.
  - `templates/ios-swiftui/` — iOS 17+ Swift 6 SwiftUI `WKWebView` host reusing the `stdio_ndjson` schema.
  - `templates/android-compose/` — Android Kotlin / Jetpack Compose Material 3 `WebView` host reusing the `stdio_ndjson` schema.
- **OS-Agnostic Starter App (`examples/hello_shell/`):**
  - Single 94-LOC `main.ferro` with zero `extern fn` and zero OS conditionals — swaps between macOS WKWebView, Linux WebKitGTK, Windows WebView2, WASM32, and TUI solely via `--plugger <lock>`.
- **Governance CLI & MCP Server (`src/architect/`):**
  - `ferro-architect` native binary providing `analyze`, `context`, `governance` (`G001`–`G004`), `design`, `plan`, `switch`, `apply`, `rollback` (SHA-256 `ReceiptMemento` + idempotent undo), `verify`, `tck`, `matrix`, and `mcp` (stdio JSON-RPC 2.0 strictly delegating `MCP -> CLI`).

## Quick Start

```sh
# Build ferro-architect
mkdir -p target/release
ferro build --plugger src/architect/architect.lock src/architect/main.ferro -o target/release/ferro-architect

# Build & launch native macOS SwiftUI host backed by pure-Ferro NDJSON bridge
ferro build --plugger examples/hello_shell/plugger.swiftui.lock examples/hello_shell/main.ferro -o target/release/hello_shell_swiftui
swift run --package-path templates/macos-swiftui

# Run full test suite (microkernel + 4-OS matrix + SwiftUI bridge + governance + MCP)
ferro test .

# Run governance & verify across targets
target/release/ferro-architect governance --json
target/release/ferro-architect matrix --json
```
