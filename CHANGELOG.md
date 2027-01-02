# Changelog

All notable changes to `Helms-AI/ferro-plugger` are documented in this file.
This project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.7.1] - 2027-01-02

### Fixed
- The library compiles with the coming Ferro 0.6.0 too, which no longer lets a program ignore the result of `validate_utf8`. It behaves the same with Ferro 0.5.2.

## [0.7.0] - 2027-01-02

### Added
- A website with documentation in `site/`.
- An app can show a page from files it ships, at a secure origin. Call `use_app_files` before `open`. The macOS WKWebView shell serves the folder at `ferro-app://localhost`, so module scripts and relative files work without a local web server. WebGPU needs this secure origin, and a macOS version that offers it. The shell refuses every path and link that leaves the folder.
- `ShellCapabilities` has `has_app_files` and `app_origin`. The new fields and the new call have defaults, so existing shells and apps still compile. A shell without this feature reports `false` and refuses the call.
- A page can send messages to the program while the window runs, and the program can answer. Loop on `next_event`, or on `kernel_next_event` to add the guard, audit and event log, and answer with `post_message`. The macOS WKWebView shell accepts messages only from the app's own origin and only up to 65,536 bytes. `has_page_messages` and `max_message_bytes` report the feature. Other shells still compile and refuse the calls.
- Events from the signed UI bridge arrive on the channel `ui-bridge`.
- The macOS WKWebView window has app, Edit and Window menus, so Copy, Paste, Select All, Undo and Quit work in the page. An app that made its own menu first keeps it.
- `set_minimum_size` limits how small the user can make the window. `has_minimum_size` reports it.

### Changed
- Checks, tests and releases use the shared Ferro pipeline, and new work goes to `develop`.
- New releases hold the library only. `ferro-architect` 0.6.0 stays available, and the [Ferro Architect](https://github.com/Helms-AI/ferro-architect) app replaces it.
- `G001` skips the product website in the top-level `site/` folder. A `site` folder anywhere else is still checked.
- The macOS SwiftUI template uses `@ferro/theme@2` release `v0.6.1`, which supplies `--ui-accent-text`.

### Fixed
- On macOS, `run_loop` returns when the window closes or the user quits. It used to keep the app running without a window, or end the process before the program could finish.
- On macOS, clicked web and mail links to another site, and `window.open`, open in the user's default app. They used to replace the page or do nothing. With app files, every move to another site does this.
- On macOS, the page has keyboard focus when the window opens.
- The macOS WKWebView shell stops the page when the shell closes. It used to keep running without a window.
- The small label on the macOS waiting page and in the `hello_shell` example is readable in the dark `ferro` theme. It uses `--ui-accent-text` and falls back to `--ui-accent`.

## [0.6.0] - 2027-01-01

### Added
- The macOS SwiftUI template can follow shared appearance preferences, macOS settings and installed data-only theme packages through the SwiftUI environment and the existing shell bridge.

### Changed
- The host bundles a native resolver built by SwiftPM and uses engine snapshots for SwiftUI and local WebViews. Fetch the locked package in `templates/macos-swiftui/ThemeEngine` before building. The old preset lookup and palette constants moved into renderer test fixtures.
- `scaffold-template` generates a standalone workspace pinned to `@ferro/theme@2` release `v0.4.0` and supports installed packages and system accessibility settings.
- The Worker exports share the guarded render path, keeping the WASM module within its existing 35 KiB budget.

## [0.5.0] - 2026-12-30

### Added
- **Pure-Ferro Atomic Design & Acyclic Layer Auditor (`ferro-architect audit-atomic [--json] [dir]`)**:
  - `AT001`: enforces strictly 1 primary component per `.ferro` file under `atoms/`, `molecules/`, `organisms/`, `templates/`, and `pages/`, and rejects legacy bundled directories/files (`controls/`, `containers/`, `layout_milestone*`, `templates/catalog.ferro`, `gauges.ferro`).
  - `AT002`: builds the cross-file symbol/reference graph across tiers 1..5 to reject upward atomic dependencies and DFS-detected dependency cycles.
  - `AT003`: enforces full `ThemeTokens` parameterization on atoms (rejects ignored `_t`/`_tokens: ThemeTokens` and hardcoded 6-digit hex colors in string emitters).
  - `AT004`: enforces clean naming hygiene and zero internal org-ops CLI coupling inside public `src/`.
- **Component Scaffolder (`ferro-architect scaffold-component --tier <t> --domain <d> --name <slug> [--out <dir>] [--json]`)**: generates a compliant 1-component-per-file `.ferro` component parameterized via `ControlBase` + `AtomThemeOverride` + `ThemeTokens` plus matching test file.
- **MCP tools**: exposed `plugger_audit_atomic` and `plugger_scaffold_component` via `ferro-architect mcp` stdio JSON-RPC 2.0.

### Changed
- Aligned version lockstep across `VERSION`, all 5 `plugin/**/plugin.json` manifests, `src/architect/main.ferro`, and `src/architect/mcp.ferro` to `0.5.0`.
- Updated CI workflow (`ferro-ci-plugin.yml@v1.1.0`) and compiler fallback path to `ferro 0.3.0`.

## [0.4.0] - 2026-12-30

### Added
- **7-tier independently FIPS 180-4 SHA-256-signed pluggable UI bridge (`@ferro/ui-bridge@1`)**: modular, `'use strict'`, standalone-loadable, double-injection idempotent host bridge tiers under strict CSP (`script-src 'none'`, zero inline `<script>` tags, zero leaked globals):
  - **Tier 1 Core** (`signed_ui_bridge_script()`): `24,039 B` raw / `10,616 B` gz9
  - **Tier 2a Framing Base** (`signed_framing_bridge_script()`): `8,614 B` raw / `3,614 B` gz9
  - **Tier 2b Framing Ext** (`signed_framing_ext_bridge_script()`): `11,743 B` raw / `4,439 B` gz9
  - **Tier 2c Framing Pro** (`signed_framing_pro_bridge_script()`): `8,625 B` raw / `3,576 B` gz9
  - **Tier 2d Enterprise Suite** (`signed_enterprise_suite_bridge_script()`): `7,637 B` raw / `2,754 B` gz9
  - **Tier 2e Overlays & AI** (`signed_enterprise_overlays_bridge_script()`): `4,126 B` raw / `1,729 B` gz9
  - **Tier 3 Studio Lab** (`signed_studio_lab_bridge_script()`): `4,354 B` raw / `2,086 B` gz9
- Wires 100% of enterprise controls and framing primitives across Waves P1–P7 (`SpreadsheetGrid`, `GanttChartPanel`, `FilterExpressionBuilder`, `PagerControl`, `DateRangePicker`, `DateTimePicker`, `TimeDurationPicker`, `MaskedTextField`, `OtpCodeInput`, `MultiColumnComboBox`, `DropDownTree`, `RangeSlider`, `ColorGradientPicker`, `SwitchToggleGroup`, `FileManagerExplorer`, `PdfDocumentViewer`, `SignaturePad`, `ImageEditorStage`, `MediaPlayerControl`, `DiagramFlowCanvas`, `OrgChartView`, `TaskBoardView`, `TileLayoutGrid`, `AppBarHeader`, `BottomNavBar`, `FloatingActionMenu`, `PanelBarNav`, `ScrollViewCarousel`, `ContextMenuSurface`, `DraggableWindowHost`, `PopoverTooltipHost`, `ChunkProgressBar`, `AiAssistPromptView`, `SpeechVoiceInputBar`).
- **Guarded `@ferro/sys-controls@1` pipeline**: 9-stage fail-closed `GuardedPipeline` + `DeadLetterSink` routing `WindowChrome`, `SystemMenuBar`, `FileDialog`, and `SafeAreaTokens` with strict `G001`–`G004` enforcement.
- **`ferro-architect` CLI & stdio JSON-RPC 2.0 MCP server (`0.4.0`)**: `analyze`, `context`, `governance` (`G001`–`G004`), `audit-ui` (`G001`–`G004` + `A001`–`A009` + WCAG AA), `scaffold-template`, `design`, `plan`, `switch`, `apply`, `rollback` (SHA-256 receipts with idempotent atomic undo), `verify`, `tck`, `matrix`, and `mcp`.
- **Multi-OS shell provider matrix (`@ferro/shell@1`)**: `macos-wkwebview`, `macos-swiftui`, `linux-webkitgtk`, `win32-webview2`, `wasm32`, and `tui` with zero cross-OS symbol bleed.

### Changed
- Aligned version lockstep across `VERSION`, `plugin/plugin.json`, `src/architect/main.ferro`, and `src/architect/mcp.ferro` to `0.4.0`.

### Verified
- `83 / 83` pure-Ferro tests passing (`ub_49`–`ub_52` standalone Node `vm` bridge suites included).
- `ferro-architect` release binary `119,232 B` (`<= 184,320 B`), `governance --json` scanning `119` files with `0` violations, `verify --json` green, zero vendor names, zero pattern-catalog names.
