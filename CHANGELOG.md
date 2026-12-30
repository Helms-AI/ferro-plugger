# Changelog

All notable changes to `Helms-AI/ferro-plugger` are documented in this file.
This project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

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
