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
  - `templates/macos-swiftui/` — Swift 6 / macOS 14+ SwiftPM app with a native Ferro theme resolver.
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
(cd templates/macos-swiftui/ThemeEngine && ferro pkg fetch --frozen)
swift run --package-path templates/macos-swiftui

# Run full test suite (microkernel + 4-OS matrix + SwiftUI bridge + governance + MCP)
ferro test .

# Run governance & verify across targets
target/release/ferro-architect governance --json
target/release/ferro-architect matrix --json
```

## Shared appearance on macOS

SwiftPM builds and bundles the resolver using Ferro 0.5.2 on `PATH` or
`FERRO_BIN`. Fetch the locked theme dependency as shown above before the
first build. Run `swift test --package-path templates/macos-swiftui` to
exercise the released Midnight fixture, native controls and local WebView.

Set `FERRO_SHARED_APPEARANCE=1` to let the SwiftUI host read
`~/.config/ferro/ui/theme/appearance.json`. Set `FERRO_THEME_HOME` to an
absolute directory to override that location. By default the host reads no
shared files. It never writes preferences or contacts a registry.

```json
{"schema_version":1,"theme":"ada.midnight","mode":"system","density":"comfortable","motion":"system","revision":1}
```

The host checks the files and macOS settings at startup and once per second
while the view is active. It publishes changes to SwiftUI through
`@Environment(\.ferroAppearance)` and to the subprocess through one NDJSON
`sys_sync` command with `sync_kind` set to `sys_sync.appearance`. Decode its
`payload` string as JSON. Each message contains the following fields.

| Field | Contents |
| --- | --- |
| `schema_version`, `request_id` | Version 1 and a unique request identifier |
| `preferences` | The six fields above, including the requested mode |
| `system` | Independent `dark`, `high_contrast` and `reduce_motion` booleans |
| `content_revision` | Host revision for installed bytes, independent of preference and OS changes |
| `package` | For a valid installation, `author`, `slug` and the original UTF-8 package string in `json` |

For the example above the engine validates `themes/ada.midnight.ferro-theme.json`
against the released `@ferro/theme-schema@1` transfer format (262,144 bytes
maximum). Missing or invalid packages fall back to `ferro` while retaining
the other preferences. Invalid or missing preferences use system mode,
comfortable density, system motion and revision zero. Replacing the package
also triggers a refresh when the preference revision stays the same.

The bundled resolver uses `@ferro/theme@2` v0.4.0 to validate every variant,
resolve aliases and apply system accessibility settings. The shell applies
the resulting snapshot to native controls, even across later `render_ir`
events. Local WebViews receive the engine's CSS variables without a reload.
Unchanged inputs reuse the previous snapshot. With sharing off, each IR
document supplies its own theme.

## Generate a themed application

```sh
target/release/ferro-architect scaffold-template --template workbench --theme cobalt-light --out target/starter --json
cd target/starter
ferro pkg fetch --frozen
ferro check --json .
CI=true ferro test .
```

The generated workspace pins `@ferro/theme@2` to `v0.4.0`. Pass the current
`ThemeEnvironment` and an installation revision to
`app_theme_snapshot(env, content_revision)` whenever the host reports a change.
With `FERRO_SHARED_APPEARANCE=1` this reads the shared files and calls
`resolve_theme_package_snapshot` for a valid installed theme. Use
`snapshot.tokens` directly for rendering. The no-argument `app_theme()` and
hex helpers use the scaffold preset's light or dark setting as their default.
The `light` alias selects `ferro-light`.
