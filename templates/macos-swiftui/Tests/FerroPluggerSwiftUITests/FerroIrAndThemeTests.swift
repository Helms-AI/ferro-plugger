import Foundation
import SwiftUI
import XCTest
@testable import FerroPluggerSwiftUI

final class FerroIrAndThemeTests: XCTestCase {

    // MARK: - 1. All 13 `swiftui-ir` Schema v1 Node Kinds

    func testDecodeAll13SwiftUiIrNodeKindsAndContainers() throws {
        let json = """
        {
          "schema_version": 1,
          "renderer": "swiftui-ir",
          "contract_id": "@ferro/renderer@1",
          "title": "Ferro Complete Surface",
          "theme": {
            "id": "ferro",
            "name": "Ferro",
            "is_dark": true,
            "bg_canvas": "#0b0d12",
            "bg_surface": "#131720",
            "bg_elevated": "#1c212e",
            "border_subtle": "#272e3f",
            "border_strong": "#3e4860",
            "text_primary": "#f1f5f9",
            "text_secondary": "#a1adbf",
            "text_muted": "#7c879b",
            "accent": "#dc2626",
            "accent_fg": "#ffffff",
            "success": "#34d399",
            "warning": "#fbbf24",
            "danger": "#f87171",
            "font_display": "\\"Syne\\", -apple-system, BlinkMacSystemFont, sans-serif",
            "font_sans": "-apple-system, BlinkMacSystemFont, \\"Segoe UI\\", Inter, sans-serif",
            "font_mono": "\\"IBM Plex Mono\\", ui-monospace, SFMono-Regular, monospace"
          },
          "nodes": [
            {
              "kind": "toolbar",
              "id": "tb_main",
              "items": [
                {"kind": "button", "id": "btn_scan", "label": "Scan Now", "tone": "primary", "action_id": "scan_deep", "disabled": false},
                {"kind": "badge", "label": "Healthy", "badge_kind": "status"}
              ]
            },
            {
              "kind": "split_pane",
              "sidebar_width": 248,
              "min_center_width": 520,
              "sidebar": [
                {
                  "kind": "sidebar_nav",
                  "title": "Ferro UI",
                  "item_count": 2,
                  "items": [
                    {"id": "nav_home", "label": "Overview", "active": true},
                    {"id": "nav_settings", "label": "Settings", "active": false}
                  ]
                }
              ],
              "center": [
                {"kind": "text", "content": "Storage Forge", "variant": "heading"},
                {"kind": "button", "id": "btn_disabled", "label": "Reclaim", "tone": "secondary", "action_id": "reclaim", "disabled": true},
                {"kind": "badge", "label": "macos-arm64", "badge_kind": "category"},
                {"kind": "toggle", "id": "tg_sip", "label": "SIP Protection", "action_id": "sip_lock", "checked": true, "protected_lock": true},
                {"kind": "form_field", "id": "in_filter", "label": "Filter items", "placeholder": "Search...", "value": "cache", "error_msg": "", "help_text": "Exact substring", "action_id": "filter"},
                {"kind": "metric_card", "label": "Reclaimable", "value": "42.8 GB", "detail": "4 categories"},
                {
                  "kind": "list_row",
                  "id": "row_1",
                  "title": "DerivedData",
                  "subtitle": "~/Library/Developer/Xcode",
                  "badge_count": 2,
                  "badges": [
                    {"kind": "badge", "label": "Safe", "badge_kind": "status"},
                    {"kind": "badge", "label": "Dev", "badge_kind": "category"}
                  ],
                  "actions": [
                    {"kind": "button", "id": "act_open", "label": "Reveal", "tone": "ghost", "action_id": "reveal_1", "disabled": false}
                  ]
                },
                {
                  "kind": "data_table",
                  "id": "tbl_items",
                  "row_count": 1,
                  "columns": ["Target", "Size"],
                  "rows": [
                    {"kind": "list_row", "id": "r_tbl", "title": "Homebrew", "subtitle": "1.2 GB", "badge_count": 0, "badges": [], "actions": []}
                  ]
                },
                {"kind": "status_banner", "tone": "warning", "message": "Volume is above 80% capacity"},
                {"kind": "divider", "label": "Controls"},
                {
                  "kind": "stack",
                  "gap": 12,
                  "horizontal": true,
                  "children": [
                    {
                      "kind": "picker",
                      "id": "pk_rule",
                      "label": "Retention Rule",
                      "selected": "oldest",
                      "action_id": "dup_rule",
                      "disabled": false,
                      "style": "menu",
                      "options": [
                        {"value": "newest", "label": "Keep Newest"},
                        {"value": "oldest", "label": "Keep Oldest"}
                      ]
                    },
                    {
                      "kind": "picker",
                      "id": "pk_cat",
                      "label": "Category",
                      "selected": "video",
                      "action_id": "large_cat",
                      "disabled": false,
                      "style": "segmented",
                      "options": [
                        {"value": "all", "label": "All"},
                        {"value": "video", "label": "Video"},
                        {"value": "archives", "label": "Archives"}
                      ]
                    },
                    {"kind": "progress", "id": "pr_lin", "label": "Indexing", "value": 3, "max_value": 4, "percent": 75, "style": "linear", "detail": "3 of 4 volumes"},
                    {"kind": "progress", "id": "pr_rad", "label": "Health", "value": 94, "max_value": 100, "percent": 94, "style": "radial", "detail": "Optimal"}
                  ]
                }
              ]
            },
            {
              "kind": "inspector",
              "title": "Details",
              "sections": [
                {"kind": "custom", "control_kind": "sparkline", "id": "sp1", "slot": "inspector.extra", "props_json": "{}", "fallback_text": "[Sparkline]"}
              ]
            }
          ],
          "slots": ["inspector.extra"]
        }
        """

        let doc = try JSONDecoder().decode(FerroIrDocument.self, from: Data(json.utf8))
        XCTAssertEqual(doc.schemaVersion, 1)
        XCTAssertEqual(doc.renderer, "swiftui-ir")
        XCTAssertEqual(doc.contractId, "@ferro/renderer@1")
        XCTAssertEqual(doc.title, "Ferro Complete Surface")
        XCTAssertEqual(doc.slots, ["inspector.extra"])
        XCTAssertEqual(doc.nodes.count, 3)

        // Verify toolbar
        guard case .toolbar(let tb) = doc.nodes[0] else {
            return XCTFail("Expected toolbar node")
        }
        XCTAssertEqual(tb.id, "tb_main")
        XCTAssertEqual(tb.items.count, 2)

        // Verify split_pane & all 13 node kinds inside center
        guard case .splitPane(let sp) = doc.nodes[1] else {
            return XCTFail("Expected split_pane node")
        }
        XCTAssertEqual(sp.sidebarWidth, 248)
        XCTAssertEqual(sp.minCenterWidth, 520)
        XCTAssertEqual(sp.sidebar.count, 1)
        XCTAssertEqual(sp.center.count, 11)

        guard case .text(let tx) = sp.center[0] else { return XCTFail("Expected text") }
        XCTAssertEqual(tx.content, "Storage Forge")
        XCTAssertEqual(tx.variant, "heading")

        guard case .button(let btn) = sp.center[1] else { return XCTFail("Expected button") }
        XCTAssertEqual(btn.id, "btn_disabled")
        XCTAssertTrue(btn.disabled)

        guard case .badge(let bg) = sp.center[2] else { return XCTFail("Expected badge") }
        XCTAssertEqual(bg.label, "macos-arm64")
        XCTAssertEqual(bg.badgeKind, "category")

        guard case .toggle(let tg) = sp.center[3] else { return XCTFail("Expected toggle") }
        XCTAssertTrue(tg.checked)
        XCTAssertTrue(tg.protectedLock)

        guard case .formField(let ff) = sp.center[4] else { return XCTFail("Expected form_field") }
        XCTAssertEqual(ff.label, "Filter items")
        XCTAssertEqual(ff.value, "cache")
        XCTAssertEqual(ff.helpText, "Exact substring")

        guard case .metricCard(let mc) = sp.center[5] else { return XCTFail("Expected metric_card") }
        XCTAssertEqual(mc.value, "42.8 GB")

        guard case .listRow(let row) = sp.center[6] else { return XCTFail("Expected list_row") }
        XCTAssertEqual(row.badges.count, 2)
        XCTAssertEqual(row.actions.count, 1)

        guard case .dataTable(let dt) = sp.center[7] else { return XCTFail("Expected data_table") }
        XCTAssertEqual(dt.columns, ["Target", "Size"])
        XCTAssertEqual(dt.rows.count, 1)

        guard case .statusBanner(let sb) = sp.center[8] else { return XCTFail("Expected status_banner") }
        XCTAssertEqual(sb.tone, "warning")

        guard case .divider(let dv) = sp.center[9] else { return XCTFail("Expected divider") }
        XCTAssertEqual(dv.label, "Controls")

        guard case .stack(let st) = sp.center[10] else { return XCTFail("Expected stack") }
        XCTAssertEqual(st.gap, 12)
        XCTAssertTrue(st.horizontal)
        XCTAssertEqual(st.children.count, 4)

        guard case .picker(let pk) = st.children[0] else { return XCTFail("Expected picker") }
        XCTAssertEqual(pk.id, "pk_rule")
        XCTAssertEqual(pk.label, "Retention Rule")
        XCTAssertEqual(pk.selected, "oldest")
        XCTAssertEqual(pk.style, "menu")
        XCTAssertEqual(pk.options.count, 2)
        XCTAssertEqual(pk.options[1].label, "Keep Oldest")

        guard case .picker(let seg) = st.children[1] else { return XCTFail("Expected segmented picker") }
        XCTAssertEqual(seg.id, "pk_cat")
        XCTAssertEqual(seg.style, "segmented")
        XCTAssertEqual(seg.selected, "video")
        XCTAssertEqual(seg.options.count, 3)

        guard case .progress(let pl) = st.children[2] else { return XCTFail("Expected linear progress") }
        XCTAssertEqual(pl.style, "linear")
        XCTAssertEqual(pl.value, 3)
        XCTAssertEqual(pl.maxValue, 4)
        XCTAssertEqual(pl.percent, 75)
        XCTAssertEqual(pl.fraction, 0.75, accuracy: 0.001)

        guard case .progress(let pr) = st.children[3] else { return XCTFail("Expected radial progress") }
        XCTAssertEqual(pr.style, "radial")
        XCTAssertEqual(pr.percent, 94)
        XCTAssertEqual(pr.detail, "Optimal")

        // Verify inspector + custom control seam
        guard case .inspector(let insp) = doc.nodes[2] else { return XCTFail("Expected inspector") }
        XCTAssertEqual(insp.title, "Details")
        guard case .custom(let cust) = insp.sections.first else { return XCTFail("Expected custom") }
        XCTAssertEqual(cust.controlKind, "sparkline")
    }

    // MARK: - 2. All 6 Official `@ferro/theme@1` Presets & Typography Tokens

    func testDecodeAllSixOfficialThemePresetsWithTypographyTokens() throws {
        let expectedIds = ["ferro", "ferro-light", "obsidian", "paper", "helms", "high-contrast"]
        XCTAssertEqual(FerroThemeTokensDTO.allPresets.map(\.id), expectedIds)

        for id in expectedIds {
            let preset = FerroThemeTokensDTO.preset(for: id)
            XCTAssertEqual(preset.id, id)
            XCTAssertFalse(preset.name.isEmpty)
            XCTAssertTrue(preset.fontDisplay.contains("Syne"), "Expected Syne display font on \(id)")
            XCTAssertTrue(preset.fontMono.contains("IBM Plex Mono"), "Expected IBM Plex Mono on \(id)")

            // Also test decoding from canonical JSON matching `ferro-ui` `themes.ferro` output
            let themeJson = """
            {
              "id": "\(preset.id)",
              "name": "\(preset.name)",
              "is_dark": \(preset.isDark ? "true" : "false"),
              "bg_canvas": "\(preset.bgCanvas)",
              "bg_surface": "\(preset.bgSurface)",
              "bg_elevated": "\(preset.bgElevated)",
              "border_subtle": "\(preset.borderSubtle)",
              "border_strong": "\(preset.borderStrong)",
              "text_primary": "\(preset.textPrimary)",
              "text_secondary": "\(preset.textSecondary)",
              "text_muted": "\(preset.textMuted)",
              "accent": "\(preset.accent)",
              "accent_fg": "\(preset.accentFg)",
              "success": "\(preset.success)",
              "warning": "\(preset.warning)",
              "danger": "\(preset.danger)",
              "font_display": "\\"Syne\\", -apple-system, BlinkMacSystemFont, sans-serif",
              "font_sans": "-apple-system, BlinkMacSystemFont, \\"Segoe UI\\", Inter, sans-serif",
              "font_mono": "\\"IBM Plex Mono\\", ui-monospace, SFMono-Regular, Menlo, Consolas, monospace"
            }
            """
            let decoded = try JSONDecoder().decode(FerroThemeTokensDTO.self, from: Data(themeJson.utf8))
            XCTAssertEqual(decoded.id, id)
            XCTAssertTrue(decoded.fontDisplay.contains("Syne"))
            XCTAssertTrue(decoded.fontMono.contains("IBM Plex Mono"))

            let resolved = FerroTheme(from: decoded)
            XCTAssertEqual(resolved.id, id)
            XCTAssertEqual(resolved.isDark, preset.isDark)
            XCTAssertEqual(resolved.displayFamily, "Syne")
            XCTAssertEqual(resolved.monoFamily, "IBM Plex Mono")
            // Ensure numericFont resolves cleanly without crashing and avoids Syne
            let _ = resolved.numericFont(24, weight: .bold)
            let _ = resolved.displayFont(18, weight: .bold)
            let _ = resolved.monoFont(12)
            let _ = resolved.bodyFont(13)
        }

        // Unknown theme ID falls back safely to Ferro dark
        XCTAssertEqual(FerroThemeTokensDTO.preset(for: "nonexistent").id, "ferro")
    }

    // MARK: - 3. Live Round-Trip of All 11 `ferro-mangodisk-core` Screens

    func testRoundTripAll11FerroMangoDiskCoreScreens() throws {
        let envBin = ProcessInfo.processInfo.environment["FERRO_CORE_BIN"]
        let defaultBin = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("../../ryanhelms/MangoDisk/ferro-app/.build/ferro-mangodisk-core")
            .standardizedFileURL.path
        let binPath = (envBin?.isEmpty == false) ? envBin! : defaultBin

        try XCTSkipUnless(
            FileManager.default.isExecutableFile(atPath: binPath),
            "ferro-mangodisk-core binary not present at \(binPath); skipping live 11-screen round-trip"
        )

        let screens = [
            "storage_cleanup",
            "storage_sunburst",
            "files_large",
            "files_duplicates",
            "system_processes",
            "system_apps",
            "system_startup",
            "system_health",
            "activity_history",
            "ai_core",
            "settings",
        ]

        var sawPicker = false
        var sawLinearProgress = false
        var sawRadialProgress = false

        for screen in screens {
            let proc = Process()
            let outPipe = Pipe()
            proc.executableURL = URL(fileURLWithPath: binPath)
            proc.arguments = ["--screen", screen]
            proc.standardOutput = outPipe
            proc.standardError = FileHandle.nullDevice
            try proc.run()
            let data = outPipe.fileHandleForReading.readDataToEndOfFile()
            proc.waitUntilExit()

            XCTAssertEqual(proc.terminationStatus, 0, "ferro-mangodisk-core exited non-zero for \(screen)")

            let envelope = try JSONDecoder().decode(FerroRenderEnvelopeDTO.self, from: data)
            XCTAssertEqual(envelope.kind, "render_ir")
            XCTAssertEqual(envelope.screen, screen)
            XCTAssertEqual(envelope.auditOk, true, "audit_ok must be true on \(screen)")
            XCTAssertEqual(envelope.ir.schemaVersion, 1)
            XCTAssertEqual(envelope.ir.renderer, "swiftui-ir")
            XCTAssertEqual(envelope.ir.contractId, "@ferro/renderer@1")
            XCTAssertTrue(envelope.ir.theme.fontDisplay.contains("Syne"))
            XCTAssertTrue(envelope.ir.theme.fontMono.contains("IBM Plex Mono"))

            // Inspect decoded toolbar & center nodes for activeScanSummary, startup badge, picker & progress coverage
            for node in envelope.ir.nodes {
                if case .toolbar(let tb) = node {
                    if let statusBadge = tb.items.compactMap({ item -> FerroBadgeNode? in
                        if case .badge(let bg) = item { return bg }
                        return nil
                    }).first {
                        XCTAssertEqual(statusBadge.badgeKind, "status")
                        XCTAssertFalse(statusBadge.label.isEmpty)
                        XCTAssertFalse(statusBadge.label.contains("("), "activeScanSummary must stay compact without trailing parentheticals")
                    }
                }
                if case .splitPane(let sp) = node {
                    for child in sp.center {
                        switch child {
                        case .picker(let pk):
                            XCTAssertFalse(pk.label.trimmingCharacters(in: .whitespaces).isEmpty)
                            XCTAssertFalse(pk.options.isEmpty)
                            sawPicker = true
                        case .progress(let pr):
                            if pr.style == "linear" { sawLinearProgress = true }
                            if pr.style == "radial" { sawRadialProgress = true }
                        case .listRow(let row) where screen == "system_startup" && row.id == "startup_status":
                            XCTAssertEqual(row.badges.first?.label, "Running")
                            XCTAssertEqual(row.badges.first?.badgeKind, "status")
                        default:
                            break
                        }
                    }
                }
            }
        }

        XCTAssertTrue(sawPicker, "Expected at least one live picker node across 11 screens")
        XCTAssertTrue(sawLinearProgress, "Expected at least one live linear progress node across 11 screens")
        XCTAssertTrue(sawRadialProgress, "Expected at least one live radial progress node across 11 screens")
    }

    // MARK: - 4. Live Parity Between `ferro-ui` Theme Tokens and `FerroThemeTokensDTO` Presets

    func testLiveSixThemeParityWithFerroMangoDiskCore() throws {
        let envBin = ProcessInfo.processInfo.environment["FERRO_CORE_BIN"]
        let defaultBin = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("../../ryanhelms/MangoDisk/ferro-app/.build/ferro-mangodisk-core")
            .standardizedFileURL.path
        let binPath = (envBin?.isEmpty == false) ? envBin! : defaultBin

        try XCTSkipUnless(
            FileManager.default.isExecutableFile(atPath: binPath),
            "ferro-mangodisk-core binary not present at \(binPath); skipping live theme parity test"
        )

        for expected in FerroThemeTokensDTO.allPresets {
            let proc = Process()
            let outPipe = Pipe()
            proc.executableURL = URL(fileURLWithPath: binPath)
            proc.arguments = ["--screen", "settings", "--theme", expected.id]
            proc.standardOutput = outPipe
            proc.standardError = FileHandle.nullDevice
            try proc.run()
            let data = outPipe.fileHandleForReading.readDataToEndOfFile()
            proc.waitUntilExit()

            XCTAssertEqual(proc.terminationStatus, 0)
            let env = try JSONDecoder().decode(FerroRenderEnvelopeDTO.self, from: data)
            let actual = env.ir.theme
            XCTAssertEqual(actual.id, expected.id)
            XCTAssertEqual(actual.name, expected.name)
            XCTAssertEqual(actual.isDark, expected.isDark)
            XCTAssertEqual(actual.bgCanvas, expected.bgCanvas)
            XCTAssertEqual(actual.bgSurface, expected.bgSurface)
            XCTAssertEqual(actual.bgElevated, expected.bgElevated)
            XCTAssertEqual(actual.borderSubtle, expected.borderSubtle)
            XCTAssertEqual(actual.borderStrong, expected.borderStrong)
            XCTAssertEqual(actual.textPrimary, expected.textPrimary)
            XCTAssertEqual(actual.textSecondary, expected.textSecondary)
            XCTAssertEqual(actual.textMuted, expected.textMuted)
            XCTAssertEqual(actual.accent, expected.accent)
            XCTAssertEqual(actual.accentFg, expected.accentFg)
            XCTAssertEqual(actual.success, expected.success)
            XCTAssertEqual(actual.warning, expected.warning)
            XCTAssertEqual(actual.danger, expected.danger)
            XCTAssertTrue(actual.fontDisplay.contains("Syne"))
            XCTAssertTrue(actual.fontMono.contains("IBM Plex Mono"))
        }
    }

    // MARK: - 5. WCAG 2.1 Contrast Verification Across All 6 `@ferro/theme@1` Presets

    func testWcagContrastRatiosAcrossAllSixThemePresets() throws {
        for preset in FerroThemeTokensDTO.allPresets {
            let minGate: Double = preset.id == "high-contrast" ? 7.0 : 4.5

            let primaryOnCanvas = FerroThemeTokensDTO.wcagContrastRatio(preset.textPrimary, preset.bgCanvas)
            let primaryOnSurface = FerroThemeTokensDTO.wcagContrastRatio(preset.textPrimary, preset.bgSurface)
            let secondaryOnCanvas = FerroThemeTokensDTO.wcagContrastRatio(preset.textSecondary, preset.bgCanvas)
            let secondaryOnSurface = FerroThemeTokensDTO.wcagContrastRatio(preset.textSecondary, preset.bgSurface)
            let accentFgOnAccent = FerroThemeTokensDTO.wcagContrastRatio(preset.accentFg, preset.accent)

            XCTAssertGreaterThanOrEqual(
                primaryOnCanvas, minGate,
                "\(preset.id) text_primary on bg_canvas ratio \(primaryOnCanvas) < \(minGate)"
            )
            XCTAssertGreaterThanOrEqual(
                primaryOnSurface, minGate,
                "\(preset.id) text_primary on bg_surface ratio \(primaryOnSurface) < \(minGate)"
            )
            XCTAssertGreaterThanOrEqual(
                secondaryOnCanvas, minGate,
                "\(preset.id) text_secondary on bg_canvas ratio \(secondaryOnCanvas) < \(minGate)"
            )
            XCTAssertGreaterThanOrEqual(
                secondaryOnSurface, minGate,
                "\(preset.id) text_secondary on bg_surface ratio \(secondaryOnSurface) < \(minGate)"
            )
            XCTAssertGreaterThanOrEqual(
                accentFgOnAccent, minGate,
                "\(preset.id) accent_fg on accent ratio \(accentFgOnAccent) < \(minGate)"
            )
        }
    }

    // MARK: - 6. Headless SwiftUI `FerroIrView` Snapshot Check for Ferro Light & High Contrast

    @MainActor
    func testFerroIrViewSnapshotFerroLightAndHighContrast() throws {
        let lightDoc = try decodeSampleDocument(theme: .ferroLight, title: "Ferro Light Preview")
        let hcDoc = try decodeSampleDocument(theme: .highContrast, title: "High Contrast Preview")

        let lightTheme = FerroTheme(from: lightDoc.theme)
        let hcTheme = FerroTheme(from: hcDoc.theme)
        XCTAssertFalse(lightTheme.isDark)
        XCTAssertTrue(hcTheme.isDark)
        XCTAssertLessThan(hcTheme.radiusSm, lightTheme.radiusSm)

        let lightImg = try renderDocumentSnapshot(lightDoc)
        let hcImg = try renderDocumentSnapshot(hcDoc)

        XCTAssertGreaterThanOrEqual(lightImg.width, 800)
        XCTAssertGreaterThanOrEqual(lightImg.height, 500)
        XCTAssertGreaterThanOrEqual(hcImg.width, 800)
        XCTAssertGreaterThanOrEqual(hcImg.height, 500)

        let lightLum = try sampleBottomRightLuminance(lightImg)
        let hcLum = try sampleBottomRightLuminance(hcImg)

        // Ferro Light canvas (#f8fafc) must render bright; High Contrast canvas (#000000) must render pure dark.
        XCTAssertGreaterThan(lightLum, 0.85, "Ferro Light snapshot canvas luminance \(lightLum) should be bright")
        XCTAssertLessThan(hcLum, 0.10, "High Contrast snapshot canvas luminance \(hcLum) should be pure dark")
        XCTAssertGreaterThan(lightLum - hcLum, 0.75, "Ferro Light and High Contrast snapshots must visually diverge")
    }

    // MARK: - Helpers

    private func decodeSampleDocument(theme: FerroThemeTokensDTO, title: String) throws -> FerroIrDocument {
        let json = """
        {
          "schema_version": 1,
          "renderer": "swiftui-ir",
          "contract_id": "@ferro/renderer@1",
          "title": "\(title)",
          "theme": {
            "id": "\(theme.id)",
            "name": "\(theme.name)",
            "is_dark": \(theme.isDark ? "true" : "false"),
            "bg_canvas": "\(theme.bgCanvas)",
            "bg_surface": "\(theme.bgSurface)",
            "bg_elevated": "\(theme.bgElevated)",
            "border_subtle": "\(theme.borderSubtle)",
            "border_strong": "\(theme.borderStrong)",
            "text_primary": "\(theme.textPrimary)",
            "text_secondary": "\(theme.textSecondary)",
            "text_muted": "\(theme.textMuted)",
            "accent": "\(theme.accent)",
            "accent_fg": "\(theme.accentFg)",
            "success": "\(theme.success)",
            "warning": "\(theme.warning)",
            "danger": "\(theme.danger)",
            "font_display": "Syne",
            "font_sans": "SF Pro",
            "font_mono": "IBM Plex Mono"
          },
          "nodes": [
            {
              "kind": "toolbar",
              "id": "tb_preview",
              "items": [
                {"kind": "button", "id": "b_primary", "label": "Run Audit", "tone": "primary", "action_id": "audit", "disabled": false},
                {"kind": "badge", "label": "\(theme.name)", "badge_kind": "status"}
              ]
            },
            {
              "kind": "split_pane",
              "sidebar_width": 200,
              "min_center_width": 520,
              "sidebar": [
                {"kind": "sidebar_nav", "title": "Views", "item_count": 1, "items": [{"id": "ov", "label": "Overview", "active": true}]}
              ],
              "center": [
                {"kind": "text", "content": "\(title)", "variant": "heading"},
                {"kind": "status_banner", "tone": "info", "message": "Driven exclusively by @Environment(.ferroTheme)"},
                {"kind": "stack", "gap": 12, "horizontal": true, "children": [
                  {"kind": "metric_card", "label": "Reclaimed", "value": "102.4 GB", "detail": "0 B errors"},
                  {"kind": "progress", "id": "pr_rad", "label": "Health", "value": 96, "max_value": 100, "percent": 96, "style": "radial", "detail": "Optimal"}
                ]},
                {"kind": "picker", "id": "pk_theme", "label": "Active Theme", "selected": "\(theme.id)", "action_id": "theme", "disabled": false, "style": "menu", "options": [{"value": "ferro-light", "label": "Ferro Light"}, {"value": "high-contrast", "label": "High Contrast"}]},
                {"kind": "picker", "id": "pk_cat", "label": "Category", "selected": "video", "action_id": "large_cat", "disabled": false, "style": "segmented", "options": [{"value": "all", "label": "All"}, {"value": "video", "label": "Video"}, {"value": "archives", "label": "Archives"}]},
                {"kind": "progress", "id": "pr_lin", "label": "Scan Progress", "value": 64, "max_value": 100, "percent": 64, "style": "linear", "detail": "64 of 100"},
                {"kind": "toggle", "id": "tg_sip", "label": "SIP Guard", "action_id": "sip", "checked": true, "protected_lock": true},
                {"kind": "divider", "label": "Details"},
                {"kind": "list_row", "id": "r_1", "title": "FerroTheme", "subtitle": "WCAG Verified", "badge_count": 1, "badges": [{"kind": "badge", "label": "AA/AAA", "badge_kind": "status"}], "actions": []}
              ]
            }
          ],
          "slots": []
        }
        """
        return try JSONDecoder().decode(FerroIrDocument.self, from: Data(json.utf8))
    }

    @MainActor
    private func renderDocumentSnapshot(_ doc: FerroIrDocument) throws -> CGImage {
        let view = FerroIrDocumentView(document: doc)
            .frame(width: 900, height: 600)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1.0
        guard let cgImage = renderer.cgImage else {
            throw NSError(domain: "FerroIrAndThemeTests", code: 1, userInfo: [NSLocalizedDescriptionKey: "ImageRenderer produced nil CGImage"])
        }
        return cgImage
    }

    private func sampleBottomRightLuminance(_ image: CGImage) throws -> Double {
        let width = image.width
        let height = image.height
        let bytesPerRow = width * 4
        var pixels = [UInt8](repeating: 0, count: height * bytesPerRow)
        guard let ctx = CGContext(
            data: &pixels,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            throw NSError(domain: "FerroIrAndThemeTests", code: 2)
        }
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        // Sample pixel inside the open canvas near the bottom-right corner
        let sx = max(0, width - 20)
        let sy = max(0, height - 20)
        let offset = sy * bytesPerRow + sx * 4
        let r = Double(pixels[offset]) / 255.0
        let g = Double(pixels[offset + 1]) / 255.0
        let b = Double(pixels[offset + 2]) / 255.0
        return 0.2126 * r + 0.7152 * g + 0.0722 * b
    }

    // MARK: - 7. Interactive Action Callbacks (`onAction` / `onToggle` / `onSelect`)

    func testFerroIrActionCallbacksAndBridgeCommands() {
        final class Box: @unchecked Sendable {
            var actions: [FerroIrAction] = []
            var toggles: [(String, Bool)] = []
            var selects: [(String, String)] = []
        }
        let box = Box()
        let router = FerroIrActionRouter(
            onAction: { box.actions.append($0) },
            onToggle: { box.toggles.append(($0, $1)) },
            onSelect: { box.selects.append(($0, $1)) }
        )

        let aNav = FerroIrAction.selectNav(id: "files_large")
        let aToggle = FerroIrAction.toggle(id: "trash", actionId: "tg_trash", checked: true)
        let aSelect = FerroIrAction.selectOption(id: "pk_large_cat", actionId: "large_cat", value: "video")
        let aBtn = FerroIrAction.button(id: "btn_scan", actionId: "scan_deep")

        router.dispatch(aNav)
        router.dispatch(aToggle)
        router.dispatch(aSelect)
        router.dispatch(aBtn)

        XCTAssertEqual(box.actions, [aNav, aToggle, aSelect, aBtn])
        XCTAssertEqual(box.toggles.count, 1)
        XCTAssertEqual(box.toggles[0].0, "trash")
        XCTAssertEqual(box.toggles[0].1, true)
        XCTAssertEqual(box.selects.count, 1)
        XCTAssertEqual(box.selects[0].0, "pk_large_cat")
        XCTAssertEqual(box.selects[0].1, "video")

        XCTAssertEqual(aNav.toBridgeCommandDictionary(), ["op": "nav", "screen": "files_large"])
        XCTAssertEqual(aToggle.toBridgeCommandDictionary(), ["op": "toggle", "id": "trash", "checked": "true"])
        XCTAssertEqual(aSelect.toBridgeCommandDictionary(), ["op": "select", "id": "pk_large_cat", "value": "video"])
        XCTAssertEqual(aBtn.toBridgeCommandDictionary(), ["op": "action", "id": "scan_deep"])
    }

    // MARK: - 8. Bidirectional MVU Round-Trip Through Live `ferro-mangodisk-core --stdio`

    func testBidirectionalMvuRoundTripWithFerroMangoDiskCoreStdio() throws {
        let envBin = ProcessInfo.processInfo.environment["FERRO_CORE_BIN"]
        let defaultBin = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("../../ryanhelms/MangoDisk/ferro-app/.build/ferro-mangodisk-core")
            .standardizedFileURL.path
        let binPath = (envBin?.isEmpty == false) ? envBin! : defaultBin

        try XCTSkipUnless(
            FileManager.default.isExecutableFile(atPath: binPath),
            "ferro-mangodisk-core binary not present at \(binPath); skipping live stdio MVU round-trip"
        )

        let proc = Process()
        let inPipe = Pipe()
        let outPipe = Pipe()
        proc.executableURL = URL(fileURLWithPath: binPath)
        proc.arguments = ["--stdio"]
        proc.standardInput = inPipe
        proc.standardOutput = outPipe
        proc.standardError = FileHandle.nullDevice
        try proc.run()

        // Drive a complete nav -> select -> action -> nav -> toggle -> theme -> nav -> select -> theme -> startup toggle -> ai_core segmented mode -> sunburst start/stop -> close session.
        let commands: [[String: String]] = [
            FerroIrAction.selectNav(id: "files_large").toBridgeCommandDictionary(),
            FerroIrAction.selectOption(id: "pk_large_cat", actionId: "large_cat", value: "video").toBridgeCommandDictionary(),
            FerroIrAction.button(id: "btn_scan_large", actionId: "scan_large").toBridgeCommandDictionary(),
            FerroIrAction.selectNav(id: "storage_cleanup").toBridgeCommandDictionary(),
            FerroIrAction.toggle(id: "trash", actionId: "trash", checked: true).toBridgeCommandDictionary(),
            ["op": "theme", "theme_id": "ferro-light"],
            FerroIrAction.selectNav(id: "files_duplicates").toBridgeCommandDictionary(),
            FerroIrAction.selectOption(id: "pk_dup_rule", actionId: "dup_rule", value: "oldest").toBridgeCommandDictionary(),
            FerroIrAction.button(id: "btn_dup_stop", actionId: "dup_stop").toBridgeCommandDictionary(),
            FerroIrAction.button(id: "btn_dup_scan", actionId: "dup_scan").toBridgeCommandDictionary(),
            ["op": "theme", "theme_id": "high-contrast"],
            FerroIrAction.selectNav(id: "system_startup").toBridgeCommandDictionary(),
            FerroIrAction.toggle(id: "startup_running", actionId: "startup_running", checked: false).toBridgeCommandDictionary(),
            FerroIrAction.selectNav(id: "ai_core").toBridgeCommandDictionary(),
            FerroIrAction.selectOption(id: "pk_ai_mode", actionId: "ai_mode", value: "propose").toBridgeCommandDictionary(),
            FerroIrAction.selectNav(id: "storage_sunburst").toBridgeCommandDictionary(),
            FerroIrAction.button(id: "btn_sunburst_ctrl", actionId: "sunburst_start").toBridgeCommandDictionary(),
            FerroIrAction.button(id: "btn_sunburst_ctrl", actionId: "sunburst_stop").toBridgeCommandDictionary(),
            ["op": "close"],
        ]

        let writer = inPipe.fileHandleForWriting
        for cmd in commands {
            var line = try JSONSerialization.data(withJSONObject: cmd)
            line.append(0x0A)
            writer.write(line)
        }
        try writer.close()

        let rawOutput = outPipe.fileHandleForReading.readDataToEndOfFile()
        proc.waitUntilExit()
        XCTAssertEqual(proc.terminationStatus, 0, "ferro-mangodisk-core --stdio should exit cleanly on close")

        let lines = String(decoding: rawOutput, as: UTF8.self)
            .split(separator: "\n", omittingEmptySubsequences: true)
        // Initial render + 18 mutating commands (`close` terminates without emitting a frame).
        XCTAssertEqual(lines.count, 19, "Expected initial frame + 18 state transition frames")

        let envelopes: [FerroRenderEnvelopeDTO] = try lines.map { line in
            let env = try JSONDecoder().decode(FerroRenderEnvelopeDTO.self, from: Data(line.utf8))
            XCTAssertEqual(env.kind, "render_ir")
            XCTAssertEqual(env.auditOk, true, "Every MVU transition must remain audit_ok == true")
            XCTAssertEqual(env.ir.schemaVersion, 1)
            return env
        }

        // Frame 0: initial storage_cleanup + ferro dark + Ready status
        XCTAssertEqual(envelopes[0].screen, "storage_cleanup")
        XCTAssertEqual(envelopes[0].theme, "ferro")
        XCTAssertEqual(findToolbarStatusBadge(in: envelopes[0].ir)?.label, "Ready")

        // Frame 1: nav -> files_large (contains segmented category chip group `pk_large_cat`)
        XCTAssertEqual(envelopes[1].screen, "files_large")
        let catPicker1 = findPicker(id: "pk_large_cat", in: envelopes[1].ir)
        XCTAssertEqual(catPicker1?.style, "segmented")
        XCTAssertEqual(catPicker1?.selected, "all")
        XCTAssertEqual(catPicker1?.options.count, 6)

        // Frame 2: select pk_large_cat -> video
        let catPicker2 = findPicker(id: "pk_large_cat", in: envelopes[2].ir)
        XCTAssertEqual(catPicker2?.selected, "video")

        // Frame 3: action scan_large -> activeScanSummary switches to compact human-first "Scanning Large Files"
        XCTAssertEqual(findToolbarStatusBadge(in: envelopes[3].ir)?.label, "Scanning Large Files")

        // Frame 5: toggle trash on storage_cleanup
        XCTAssertEqual(envelopes[5].screen, "storage_cleanup")
        let forge5 = findCustom(id: "screen_storage_cleanup", in: envelopes[5].ir)
        XCTAssertTrue(forge5?.propsJson.contains("\"trash\":true") == true)

        // Frame 6: theme -> ferro-light
        XCTAssertEqual(envelopes[6].theme, "ferro-light")
        XCTAssertFalse(envelopes[6].ir.theme.isDark)
        XCTAssertEqual(envelopes[6].ir.theme.bgCanvas, "#f8fafc")

        // Frame 8, 9, 10: nav -> files_duplicates, select pk_dup_rule -> oldest, dup_stop -> state-honest banner, dup_scan -> resumed
        XCTAssertEqual(envelopes[8].screen, "files_duplicates")
        let dupPicker8 = findPicker(id: "pk_dup_rule", in: envelopes[8].ir)
        XCTAssertEqual(dupPicker8?.style, "menu")
        XCTAssertEqual(dupPicker8?.selected, "oldest")
        XCTAssertTrue(findCustom(id: "screen_files_duplicates", in: envelopes[9].ir)?.propsJson.contains("\"stopped\":true") == true)
        XCTAssertEqual(findStatusBanner(in: envelopes[9].ir)?.message, "Scan stopped — click Scan to resume.")
        XCTAssertTrue(findCustom(id: "screen_files_duplicates", in: envelopes[10].ir)?.propsJson.contains("\"stopped\":false") == true)
        XCTAssertNil(findStatusBanner(in: envelopes[10].ir))
        XCTAssertEqual(findToolbarStatusBadge(in: envelopes[10].ir)?.label, "Scanning Duplicates")

        // Frame 11: theme -> high-contrast
        XCTAssertEqual(envelopes[11].theme, "high-contrast")
        XCTAssertEqual(envelopes[11].ir.theme.bgCanvas, "#000000")
        XCTAssertEqual(envelopes[11].ir.theme.accent, "#ffd400")

        // Frame 12 & 13: system_startup `isRunning` badge ("Running" -> toggle -> "Stopped")
        XCTAssertEqual(envelopes[12].screen, "system_startup")
        XCTAssertEqual(findListRow(id: "startup_status", in: envelopes[12].ir)?.badges.first?.label, "Running")
        XCTAssertTrue(findCustom(id: "screen_system_startup", in: envelopes[12].ir)?.propsJson.contains("\"is_running\":true") == true)
        XCTAssertEqual(findListRow(id: "startup_status", in: envelopes[13].ir)?.badges.first?.label, "Stopped")
        XCTAssertTrue(findCustom(id: "screen_system_startup", in: envelopes[13].ir)?.propsJson.contains("\"is_running\":false") == true)

        // Frame 14 & 15: ai_core truthful 2-option segmented `Read-only | Propose` picker
        XCTAssertEqual(envelopes[14].screen, "ai_core")
        let aiPicker14 = findPicker(id: "pk_ai_mode", in: envelopes[14].ir)
        XCTAssertEqual(aiPicker14?.style, "segmented")
        XCTAssertEqual(aiPicker14?.selected, "readonly")
        XCTAssertEqual(aiPicker14?.options.map(\.label), ["Read-only", "Propose"])
        XCTAssertTrue(findCustom(id: "screen_ai_core", in: envelopes[14].ir)?.propsJson.contains("\"mode\":\"readonly\"") == true)
        let aiPicker15 = findPicker(id: "pk_ai_mode", in: envelopes[15].ir)
        XCTAssertEqual(aiPicker15?.selected, "propose")
        XCTAssertTrue(findCustom(id: "screen_ai_core", in: envelopes[15].ir)?.propsJson.contains("\"mode\":\"propose\"") == true)

        // Frame 16, 17, 18: storage_sunburst Analyze Disk -> Stop -> Analyze Disk cycle
        XCTAssertEqual(envelopes[16].screen, "storage_sunburst")
        XCTAssertEqual(findButton(id: "btn_sunburst_ctrl", in: envelopes[16].ir)?.label, "Analyze Disk")
        XCTAssertEqual(findButton(id: "btn_sunburst_ctrl", in: envelopes[16].ir)?.actionId, "sunburst_start")
        XCTAssertEqual(findButton(id: "btn_sunburst_ctrl", in: envelopes[17].ir)?.label, "Stop")
        XCTAssertEqual(findButton(id: "btn_sunburst_ctrl", in: envelopes[17].ir)?.actionId, "sunburst_stop")
        XCTAssertEqual(findToolbarStatusBadge(in: envelopes[17].ir)?.label, "Analyzing Disk")
        XCTAssertTrue(findCustom(id: "screen_storage_sunburst", in: envelopes[17].ir)?.propsJson.contains("\"analyzing\":true") == true)
        XCTAssertEqual(findButton(id: "btn_sunburst_ctrl", in: envelopes[18].ir)?.label, "Analyze Disk")
        XCTAssertTrue(findCustom(id: "screen_storage_sunburst", in: envelopes[18].ir)?.propsJson.contains("\"analyzing\":false") == true)
    }

    // MARK: - 9. Segmented `FerroIrChipGroup` + `Progress` Interactive & Pixel Smoke (`Ferro Light` & `Paper`)

    @MainActor
    func testFerroIrSegmentedPickerAndProgressLightThemesInteractiveSmoke() throws {
        let categories: [(String, String)] = [
            ("all", "All"),
            ("video", "Video"),
            ("archives", "Archives"),
            ("images", "Disk Images"),
            ("models", "Models"),
            ("packages", "Packages"),
        ]

        // 1. Verify interactive chip selection & action routing across all 6 File Radar categories.
        final class SelectionRecorder: @unchecked Sendable {
            var selects: [(String, String)] = []
            var commands: [[String: String]] = []
        }
        let recorder = SelectionRecorder()
        let router = FerroIrActionRouter(
            onAction: { recorder.commands.append($0.toBridgeCommandDictionary()) },
            onSelect: { recorder.selects.append(($0, $1)) }
        )

        for (value, _) in categories {
            router.dispatch(.selectOption(id: "pk_large_cat", actionId: "large_cat", value: value))
        }
        XCTAssertEqual(recorder.selects.map(\.0), Array(repeating: "pk_large_cat", count: 6))
        XCTAssertEqual(recorder.selects.map(\.1), categories.map(\.0))
        XCTAssertEqual(recorder.commands.count, 6)
        XCTAssertEqual(recorder.commands[3], ["op": "select", "id": "pk_large_cat", "value": "images"])

        // 2. Render full 6-category File Radar segmented picker + linear & radial progress under Ferro Light & Paper.
        let lightChecks: [(FerroThemeTokensDTO, String)] = [
            (.ferroLight, "crimson"),
            (.paper, "cobalt"),
        ]

        for (preset, accentFamily) in lightChecks {
            let doc = try decodeFileRadarChipAndProgressDocument(theme: preset, selectedCategory: "models")
            let theme = FerroTheme(from: doc.theme)
            XCTAssertFalse(theme.isDark, "\(preset.id) must be a light theme")

            // Verify crisp contrast gates for chip labels, selected pill, and progress metrics.
            XCTAssertGreaterThanOrEqual(
                FerroThemeTokensDTO.wcagContrastRatio(preset.accentFg, preset.accent), 4.5,
                "\(preset.id) selected chip accent contrast must pass WCAG AA"
            )
            XCTAssertGreaterThanOrEqual(
                FerroThemeTokensDTO.wcagContrastRatio(preset.textPrimary, preset.bgSurface), 12.0,
                "\(preset.id) primary text on surface must remain razor-sharp"
            )
            XCTAssertGreaterThanOrEqual(
                FerroThemeTokensDTO.wcagContrastRatio(preset.textSecondary, preset.bgSurface), 7.0,
                "\(preset.id) unselected chip text on surface must exceed 7:1"
            )

            let view = FerroIrDocumentView(document: doc, onAction: { router.dispatch($0) })
                .frame(width: 860, height: 420)
            let renderer = ImageRenderer(content: view)
            renderer.scale = 1.0
            guard let cgImage = renderer.cgImage else {
                return XCTFail("ImageRenderer produced nil CGImage for \(preset.id)")
            }

            XCTAssertGreaterThanOrEqual(cgImage.width, 820)
            XCTAssertGreaterThanOrEqual(cgImage.height, 380)

            let stats = try analyzeLightThemePixels(cgImage)
            // Bright canvas luminance (> 0.90) on both Ferro Light (#f8fafc) and Paper (#fafaf9)
            XCTAssertGreaterThan(
                stats.canvasLuminance, 0.90,
                "\(preset.id) canvas luminance \(stats.canvasLuminance) must stay bright"
            )
            // Crisp dark typography / ink pixels rendered for all 6 category chips + progress labels
            XCTAssertGreaterThanOrEqual(
                stats.darkInkPixels, 300,
                "\(preset.id) must render crisp dark typography pixels (got \(stats.darkInkPixels))"
            )
            // Theme-driven accent pixels (selected Models chip + linear bar + radial arc)
            if accentFamily == "crimson" {
                XCTAssertGreaterThanOrEqual(
                    stats.crimsonAccentPixels, 400,
                    "Ferro Light must render crimson accent pixels for active chip & progress (got \(stats.crimsonAccentPixels))"
                )
                XCTAssertLessThan(
                    stats.cobaltAccentPixels, 50,
                    "Ferro Light must not leak cobalt pixels (got \(stats.cobaltAccentPixels))"
                )
            } else {
                XCTAssertGreaterThanOrEqual(
                    stats.cobaltAccentPixels, 400,
                    "Paper must render cobalt accent pixels for active chip & progress (got \(stats.cobaltAccentPixels))"
                )
                XCTAssertLessThan(
                    stats.crimsonAccentPixels, 50,
                    "Paper must not leak crimson pixels (got \(stats.crimsonAccentPixels))"
                )
            }
        }
    }

    private struct PixelStats {
        let canvasLuminance: Double
        let darkInkPixels: Int
        let crimsonAccentPixels: Int
        let cobaltAccentPixels: Int
    }

    private func decodeFileRadarChipAndProgressDocument(
        theme: FerroThemeTokensDTO,
        selectedCategory: String
    ) throws -> FerroIrDocument {
        let json = """
        {
          "schema_version": 1,
          "renderer": "swiftui-ir",
          "contract_id": "@ferro/renderer@1",
          "title": "FerroDisk · File Radar",
          "theme": {
            "id": "\(theme.id)",
            "name": "\(theme.name)",
            "is_dark": \(theme.isDark ? "true" : "false"),
            "bg_canvas": "\(theme.bgCanvas)",
            "bg_surface": "\(theme.bgSurface)",
            "bg_elevated": "\(theme.bgElevated)",
            "border_subtle": "\(theme.borderSubtle)",
            "border_strong": "\(theme.borderStrong)",
            "text_primary": "\(theme.textPrimary)",
            "text_secondary": "\(theme.textSecondary)",
            "text_muted": "\(theme.textMuted)",
            "accent": "\(theme.accent)",
            "accent_fg": "\(theme.accentFg)",
            "success": "\(theme.success)",
            "warning": "\(theme.warning)",
            "danger": "\(theme.danger)",
            "font_display": "Syne",
            "font_sans": "SF Pro",
            "font_mono": "IBM Plex Mono"
          },
          "nodes": [
            {
              "kind": "toolbar",
              "id": "tb_radar",
              "items": [
                {"kind": "text", "content": "File Radar", "variant": "heading"},
                {"kind": "badge", "label": "Scanning Large Files", "badge_kind": "status"}
              ]
            },
            {
              "kind": "stack",
              "gap": 16,
              "horizontal": false,
              "children": [
                {
                  "kind": "picker",
                  "id": "pk_large_cat",
                  "label": "Category",
                  "selected": "\(selectedCategory)",
                  "action_id": "large_cat",
                  "disabled": false,
                  "style": "segmented",
                  "options": [
                    {"value": "all", "label": "All"},
                    {"value": "video", "label": "Video"},
                    {"value": "archives", "label": "Archives"},
                    {"value": "images", "label": "Disk Images"},
                    {"value": "models", "label": "Models"},
                    {"value": "packages", "label": "Packages"}
                  ]
                },
                {
                  "kind": "stack",
                  "gap": 16,
                  "horizontal": true,
                  "children": [
                    {"kind": "progress", "id": "pr_large_scan", "label": "Radar Scan", "value": 72, "max_value": 100, "percent": 72, "style": "linear", "detail": "Scanning Large Files"},
                    {"kind": "progress", "id": "pr_disk_ring", "label": "Disk Usage", "value": 68, "max_value": 100, "percent": 68, "style": "radial", "detail": "Active volume"}
                  ]
                }
              ]
            }
          ],
          "slots": []
        }
        """
        return try JSONDecoder().decode(FerroIrDocument.self, from: Data(json.utf8))
    }

    private func analyzeLightThemePixels(_ image: CGImage) throws -> PixelStats {
        let width = image.width
        let height = image.height
        let bytesPerRow = width * 4
        var pixels = [UInt8](repeating: 0, count: height * bytesPerRow)
        guard let ctx = CGContext(
            data: &pixels,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            throw NSError(domain: "FerroIrAndThemeTests", code: 3)
        }
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))

        let sx = max(0, width - 20)
        let sy = max(0, height - 20)
        let cOff = sy * bytesPerRow + sx * 4
        let canvasLum = 0.2126 * (Double(pixels[cOff]) / 255.0)
            + 0.7152 * (Double(pixels[cOff + 1]) / 255.0)
            + 0.0722 * (Double(pixels[cOff + 2]) / 255.0)

        var darkInk = 0
        var crimson = 0
        var cobalt = 0
        for y in 0..<height {
            let rowStart = y * bytesPerRow
            for x in 0..<width {
                let off = rowStart + x * 4
                let r = Double(pixels[off]) / 255.0
                let g = Double(pixels[off + 1]) / 255.0
                let b = Double(pixels[off + 2]) / 255.0
                let lum = 0.2126 * r + 0.7152 * g + 0.0722 * b
                if lum < 0.35 && abs(r - g) < 0.15 && abs(g - b) < 0.15 {
                    darkInk += 1
                }
                if r > 0.65 && g < 0.30 && b < 0.30 {
                    crimson += 1
                }
                if b > 0.65 && r < 0.32 && g < 0.55 {
                    cobalt += 1
                }
            }
        }
        return PixelStats(
            canvasLuminance: canvasLum,
            darkInkPixels: darkInk,
            crimsonAccentPixels: crimson,
            cobaltAccentPixels: cobalt
        )
    }

    // MARK: - 10. Unthemed `ThemedSwitch` ON vs OFF Contrast (`Ferro Dark`, `Ferro Light`, `Paper`)

    @MainActor
    func testThemedSwitchOnOffContrastAcrossFerroDarkFerroLightAndPaper() throws {
        let themeCases: [(FerroThemeTokensDTO, String)] = [
            (.ferro, "crimson"),
            (.ferroLight, "crimson"),
            (.paper, "cobalt"),
        ]

        for (preset, accentFamily) in themeCases {
            let theme = FerroTheme(from: preset)

            let onView = ZStack {
                theme.surface
                ThemedSwitch(isOn: true) { _ in }
            }
            .frame(width: 80, height: 44)
            .ferroTheme(theme)

            let offView = ZStack {
                theme.surface
                ThemedSwitch(isOn: false) { _ in }
            }
            .frame(width: 80, height: 44)
            .ferroTheme(theme)

            let onRenderer = ImageRenderer(content: onView)
            onRenderer.scale = 2.0
            let offRenderer = ImageRenderer(content: offView)
            offRenderer.scale = 2.0

            guard let onImage = onRenderer.cgImage, let offImage = offRenderer.cgImage else {
                return XCTFail("ImageRenderer produced nil CGImage for ThemedSwitch on \(preset.id)")
            }

            let onPixels = try decodeRgbaPixels(onImage)
            let offPixels = try decodeRgbaPixels(offImage)
            XCTAssertEqual(onPixels.count, offPixels.count)

            let onCounts = countSwitchPixels(onPixels, width: onImage.width, height: onImage.height, preset: preset)
            let offCounts = countSwitchPixels(offPixels, width: offImage.width, height: offImage.height, preset: preset)

            // 1. ON state renders unmistakable `theme.accent` track fill + bright `theme.accentFg` right thumb.
            if accentFamily == "crimson" {
                XCTAssertGreaterThanOrEqual(
                    onCounts.crimsonPixels, 600,
                    "\(preset.id) ON ThemedSwitch must render strong crimson accent track (got \(onCounts.crimsonPixels))"
                )
                XCTAssertLessThan(onCounts.cobaltPixels, 20)
            } else {
                XCTAssertGreaterThanOrEqual(
                    onCounts.cobaltPixels, 600,
                    "\(preset.id) ON ThemedSwitch must render strong cobalt accent track (got \(onCounts.cobaltPixels))"
                )
                XCTAssertLessThan(onCounts.crimsonPixels, 20)
            }
            XCTAssertGreaterThanOrEqual(
                onCounts.rightHalfBrightThumbPixels, 250,
                "\(preset.id) ON ThemedSwitch must render high-contrast thumb on right (got \(onCounts.rightHalfBrightThumbPixels))"
            )

            // 2. OFF state renders zero accent bleed and crisp `theme.elevated` + `theme.borderStrong` track/border.
            XCTAssertLessThan(
                offCounts.crimsonPixels, 15,
                "\(preset.id) OFF ThemedSwitch must not leak crimson accent (got \(offCounts.crimsonPixels))"
            )
            XCTAssertLessThan(
                offCounts.cobaltPixels, 15,
                "\(preset.id) OFF ThemedSwitch must not leak cobalt accent (got \(offCounts.cobaltPixels))"
            )
            XCTAssertGreaterThanOrEqual(
                offCounts.borderStrongPixels, 120,
                "\(preset.id) OFF ThemedSwitch must render crisp borderStrong edge (got \(offCounts.borderStrongPixels))"
            )
            XCTAssertGreaterThanOrEqual(
                offCounts.elevatedTrackPixels, 300,
                "\(preset.id) OFF ThemedSwitch must render theme.elevated track (got \(offCounts.elevatedTrackPixels))"
            )

            // 3. ON vs OFF must strongly diverge in rendered pixels.
            var diffPixels = 0
            for idx in stride(from: 0, to: onPixels.count, by: 4) {
                let dr = abs(Int(onPixels[idx]) - Int(offPixels[idx]))
                let dg = abs(Int(onPixels[idx + 1]) - Int(offPixels[idx + 1]))
                let db = abs(Int(onPixels[idx + 2]) - Int(offPixels[idx + 2]))
                if dr + dg + db > 45 {
                    diffPixels += 1
                }
            }
            XCTAssertGreaterThanOrEqual(
                diffPixels, 1200,
                "\(preset.id) ON vs OFF ThemedSwitch snapshots must unmistakably differ (got \(diffPixels) px)"
            )
        }

        // 4. Verify `FerroIrDocumentView` toggle nodes render via `ThemedSwitch` on Ferro Light (zero washed-out native gray).
        let toggleJson = """
        {
          "schema_version": 1,
          "renderer": "swiftui-ir",
          "contract_id": "@ferro/renderer@1",
          "title": "Switch Verification",
          "theme": {
            "id": "ferro-light",
            "name": "Ferro Light",
            "is_dark": false,
            "bg_canvas": "#f8fafc",
            "bg_surface": "#ffffff",
            "bg_elevated": "#f1f5f9",
            "border_subtle": "#cbd5e1",
            "border_strong": "#94a3b8",
            "text_primary": "#0f172a",
            "text_secondary": "#475569",
            "text_muted": "#64748b",
            "accent": "#dc2626",
            "accent_fg": "#ffffff",
            "success": "#059669",
            "warning": "#b45309",
            "danger": "#dc2626",
            "font_display": "Syne",
            "font_sans": "SF Pro",
            "font_mono": "IBM Plex Mono"
          },
          "nodes": [
            {
              "kind": "stack",
              "gap": 12,
              "horizontal": false,
              "children": [
                {"kind": "toggle", "id": "tg_on", "label": "Developer Caches", "action_id": "dev_caches", "checked": true, "protected_lock": false},
                {"kind": "toggle", "id": "tg_off", "label": "Trash", "action_id": "trash", "checked": false, "protected_lock": false}
              ]
            }
          ],
          "slots": []
        }
        """
        let toggleDoc = try JSONDecoder().decode(FerroIrDocument.self, from: Data(toggleJson.utf8))
        let docRenderer = ImageRenderer(content: FerroIrDocumentView(document: toggleDoc).frame(width: 320, height: 120))
        docRenderer.scale = 2.0
        guard let docImg = docRenderer.cgImage else {
            return XCTFail("ImageRenderer produced nil CGImage for FerroIrDocumentView toggles")
        }
        let docPixels = try decodeRgbaPixels(docImg)
        let docCounts = countSwitchPixels(docPixels, width: docImg.width, height: docImg.height, preset: .ferroLight)
        XCTAssertGreaterThanOrEqual(
            docCounts.crimsonPixels, 600,
            "FerroIrToggleAtom on Ferro Light must render unmistakable crimson ThemedSwitch ON track (got \(docCounts.crimsonPixels))"
        )
    }

    private struct SwitchPixelCounts {
        let crimsonPixels: Int
        let cobaltPixels: Int
        let rightHalfBrightThumbPixels: Int
        let borderStrongPixels: Int
        let elevatedTrackPixels: Int
    }

    private func decodeRgbaPixels(_ image: CGImage) throws -> [UInt8] {
        let width = image.width
        let height = image.height
        let bytesPerRow = width * 4
        var pixels = [UInt8](repeating: 0, count: height * bytesPerRow)
        guard let ctx = CGContext(
            data: &pixels,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            throw NSError(domain: "FerroIrAndThemeTests", code: 4)
        }
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        return pixels
    }

    private func parseHexRgb(_ hex: String) -> (Int, Int, Int) {
        let clean = hex.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
        var v: UInt64 = 0
        Scanner(string: clean).scanHexInt64(&v)
        return (Int((v >> 16) & 0xff), Int((v >> 8) & 0xff), Int(v & 0xff))
    }

    private func countSwitchPixels(
        _ pixels: [UInt8],
        width: Int,
        height: Int,
        preset: FerroThemeTokensDTO
    ) -> SwitchPixelCounts {
        let (br, bg, bb) = parseHexRgb(preset.borderStrong)
        let (er, eg, eb) = parseHexRgb(preset.bgElevated)

        var crimson = 0
        var cobalt = 0
        var rightBright = 0
        var borderStrong = 0
        var elevatedTrack = 0
        let bytesPerRow = width * 4

        for y in 0..<height {
            let row = y * bytesPerRow
            for x in 0..<width {
                let off = row + x * 4
                let r = Int(pixels[off])
                let g = Int(pixels[off + 1])
                let b = Int(pixels[off + 2])
                let rf = Double(r) / 255.0
                let gf = Double(g) / 255.0
                let bf = Double(b) / 255.0
                let lum = 0.2126 * rf + 0.7152 * gf + 0.0722 * bf

                if rf > 0.65 && gf < 0.30 && bf < 0.30 {
                    crimson += 1
                }
                if bf > 0.65 && rf < 0.32 && gf < 0.55 {
                    cobalt += 1
                }
                // Strictly inside the centered 76x44 (at 2x) capsule's right half: x in [82..114], y in [26..62]
                if x >= (width / 2 + 2) && x <= (width / 2 + 34)
                    && y >= (height / 2 - 18) && y <= (height / 2 + 18)
                    && lum > 0.90 {
                    rightBright += 1
                }
                if abs(r - br) <= 28 && abs(g - bg) <= 28 && abs(b - bb) <= 28 {
                    borderStrong += 1
                }
                if abs(r - er) <= 18 && abs(g - eg) <= 18 && abs(b - eb) <= 18 {
                    elevatedTrack += 1
                }
            }
        }
        return SwitchPixelCounts(
            crimsonPixels: crimson,
            cobaltPixels: cobalt,
            rightHalfBrightThumbPixels: rightBright,
            borderStrongPixels: borderStrong,
            elevatedTrackPixels: elevatedTrack
        )
    }

    // MARK: - 11. `High Contrast` (AAA) & `Obsidian` Pixel Contrast (`ThemedSwitch`, `FerroIrChipGroup`, `Progress`)

    @MainActor
    func testHighContrastAndObsidianThemedSwitchChipGroupAndProgressPixelContrast() throws {
        // 1. Verify WCAG 2.1 AAA (>= 7.0:1) on High Contrast and AA/AAA gates on Obsidian across every semantic pair.
        let hc = FerroThemeTokensDTO.highContrast
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(hc.textPrimary, hc.bgCanvas), 20.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(hc.textPrimary, hc.bgSurface), 19.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(hc.textPrimary, hc.bgElevated), 17.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(hc.textSecondary, hc.bgSurface), 15.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(hc.textMuted, hc.bgSurface), 12.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(hc.accentFg, hc.accent), 14.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(hc.accent, hc.bgCanvas), 14.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(hc.accent, hc.bgSurface), 13.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(hc.borderStrong, hc.bgElevated), 17.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(hc.success, hc.bgSurface), 10.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(hc.warning, hc.bgSurface), 14.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(hc.danger, hc.bgSurface), 7.0)

        let obs = FerroThemeTokensDTO.obsidian
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(obs.textPrimary, obs.bgCanvas), 15.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(obs.textPrimary, obs.bgSurface), 14.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(obs.textSecondary, obs.bgSurface), 7.5)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(obs.textMuted, obs.bgSurface), 4.5)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(obs.accentFg, obs.accent), 8.5)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(obs.accent, obs.bgCanvas), 8.5)

        // 2. Verify `ThemedSwitch` ON vs OFF rendered pixel contrast on both High Contrast and Obsidian.
        for preset in [hc, obs] {
            let theme = FerroTheme(from: preset)
            XCTAssertEqual(theme.isHighContrast, preset.id == "high-contrast")

            let onView = ZStack {
                theme.surface
                ThemedSwitch(isOn: true) { _ in }
            }
            .frame(width: 80, height: 44)
            .ferroTheme(theme)

            let offView = ZStack {
                theme.surface
                ThemedSwitch(isOn: false) { _ in }
            }
            .frame(width: 80, height: 44)
            .ferroTheme(theme)

            let onRenderer = ImageRenderer(content: onView)
            onRenderer.scale = 2.0
            let offRenderer = ImageRenderer(content: offView)
            offRenderer.scale = 2.0

            guard let onImg = onRenderer.cgImage, let offImg = offRenderer.cgImage else {
                return XCTFail("ImageRenderer produced nil CGImage for \(preset.id) ThemedSwitch")
            }

            let onPixels = try decodeRgbaPixels(onImg)
            let offPixels = try decodeRgbaPixels(offImg)
            let onMetrics = analyzeDarkAccentSwitch(onPixels, width: onImg.width, height: onImg.height, preset: preset)
            let offMetrics = analyzeDarkAccentSwitch(offPixels, width: offImg.width, height: offImg.height, preset: preset)

            if preset.id == "high-contrast" {
                // ON: vivid #ffd400 yellow track + pure #000000 black thumb on right (14.67:1 AAA)
                XCTAssertGreaterThanOrEqual(
                    onMetrics.yellowAccentPixels, 600,
                    "High Contrast ON ThemedSwitch must render strong yellow accent track (got \(onMetrics.yellowAccentPixels))"
                )
                XCTAssertLessThan(onMetrics.skyCyanAccentPixels, 20)
                XCTAssertGreaterThanOrEqual(
                    onMetrics.rightHalfDarkThumbPixels, 250,
                    "High Contrast ON ThemedSwitch must render pure-black right thumb (got \(onMetrics.rightHalfDarkThumbPixels))"
                )
                // OFF: zero yellow bleed, pure-white borderStrong + dark elevated track + bright white left thumb
                XCTAssertLessThan(offMetrics.yellowAccentPixels, 15)
                XCTAssertGreaterThanOrEqual(offMetrics.borderStrongPixels, 120)
                XCTAssertGreaterThanOrEqual(offMetrics.elevatedTrackPixels, 300)
                XCTAssertGreaterThanOrEqual(offMetrics.leftHalfBrightThumbPixels, 250)
            } else {
                // Obsidian ON: vivid #38bdf8 sky-cyan track + deep #08121f midnight right thumb (9.6:1 AAA)
                XCTAssertGreaterThanOrEqual(
                    onMetrics.skyCyanAccentPixels, 600,
                    "Obsidian ON ThemedSwitch must render strong sky-cyan accent track (got \(onMetrics.skyCyanAccentPixels))"
                )
                XCTAssertLessThan(onMetrics.yellowAccentPixels, 20)
                XCTAssertGreaterThanOrEqual(
                    onMetrics.rightHalfDarkThumbPixels, 250,
                    "Obsidian ON ThemedSwitch must render dark midnight right thumb (got \(onMetrics.rightHalfDarkThumbPixels))"
                )
                // Obsidian OFF: zero sky-cyan bleed, borderStrong + elevated track + bright ice left thumb
                XCTAssertLessThan(offMetrics.skyCyanAccentPixels, 15)
                XCTAssertGreaterThanOrEqual(offMetrics.borderStrongPixels, 120)
                XCTAssertGreaterThanOrEqual(offMetrics.elevatedTrackPixels, 300)
                XCTAssertGreaterThanOrEqual(offMetrics.leftHalfBrightThumbPixels, 250)
            }

            var diffPixels = 0
            for idx in stride(from: 0, to: onPixels.count, by: 4) {
                let delta = abs(Int(onPixels[idx]) - Int(offPixels[idx]))
                    + abs(Int(onPixels[idx + 1]) - Int(offPixels[idx + 1]))
                    + abs(Int(onPixels[idx + 2]) - Int(offPixels[idx + 2]))
                if delta > 45 {
                    diffPixels += 1
                }
            }
            XCTAssertGreaterThanOrEqual(
                diffPixels, 1200,
                "\(preset.id) ON vs OFF ThemedSwitch must unmistakably diverge (got \(diffPixels) px)"
            )
        }

        // 3. Verify full composite surface (`FerroIrChipGroup` + `Progress` linear/radial + `ThemedSwitch` ON/OFF)
        // under both High Contrast and Obsidian.
        for preset in [hc, obs] {
            let doc = try decodeCompositeControlSurfaceDocument(theme: preset)
            let renderer = ImageRenderer(content: FerroIrDocumentView(document: doc).frame(width: 860, height: 460))
            renderer.scale = 1.0
            guard let img = renderer.cgImage else {
                return XCTFail("ImageRenderer produced nil CGImage for \(preset.id) composite surface")
            }

            let pixels = try decodeRgbaPixels(img)
            let w = img.width
            let h = img.height
            let bpr = w * 4
            let cOff = max(0, h - 20) * bpr + max(0, w - 20) * 4
            let canvasLum = 0.2126 * (Double(pixels[cOff]) / 255.0)
                + 0.7152 * (Double(pixels[cOff + 1]) / 255.0)
                + 0.0722 * (Double(pixels[cOff + 2]) / 255.0)

            var brightTextOrBorder = 0
            var yellowAccent = 0
            var skyCyanAccent = 0
            var crimsonLeak = 0
            for idx in stride(from: 0, to: pixels.count, by: 4) {
                let r = Double(pixels[idx]) / 255.0
                let g = Double(pixels[idx + 1]) / 255.0
                let b = Double(pixels[idx + 2]) / 255.0
                let lum = 0.2126 * r + 0.7152 * g + 0.0722 * b
                if lum > 0.65 && abs(r - g) < 0.20 && abs(g - b) < 0.20 {
                    brightTextOrBorder += 1
                }
                if r > 0.85 && g > 0.70 && b < 0.20 {
                    yellowAccent += 1
                }
                if r < 0.35 && g > 0.60 && b > 0.85 {
                    skyCyanAccent += 1
                }
                if r > 0.65 && g < 0.30 && b < 0.30 {
                    crimsonLeak += 1
                }
            }

            if preset.id == "high-contrast" {
                XCTAssertLessThan(canvasLum, 0.05, "High Contrast canvas must be pure black (got \(canvasLum))")
                XCTAssertGreaterThanOrEqual(brightTextOrBorder, 500, "High Contrast must render crisp white text/borders")
                XCTAssertGreaterThanOrEqual(yellowAccent, 600, "High Contrast must render vivid #ffd400 accents (got \(yellowAccent))")
                XCTAssertLessThan(skyCyanAccent, 50)
                XCTAssertLessThan(crimsonLeak, 50)
            } else {
                XCTAssertLessThan(canvasLum, 0.08, "Obsidian canvas must stay deep dark (got \(canvasLum))")
                XCTAssertGreaterThanOrEqual(brightTextOrBorder, 350, "Obsidian must render crisp bright typography")
                XCTAssertGreaterThanOrEqual(skyCyanAccent, 600, "Obsidian must render vivid #38bdf8 sky-cyan accents (got \(skyCyanAccent))")
                XCTAssertLessThan(yellowAccent, 50)
                XCTAssertLessThan(crimsonLeak, 50)
            }
        }
    }

    private struct DarkAccentSwitchMetrics {
        let yellowAccentPixels: Int
        let skyCyanAccentPixels: Int
        let rightHalfDarkThumbPixels: Int
        let leftHalfBrightThumbPixels: Int
        let borderStrongPixels: Int
        let elevatedTrackPixels: Int
    }

    private func analyzeDarkAccentSwitch(
        _ pixels: [UInt8],
        width: Int,
        height: Int,
        preset: FerroThemeTokensDTO
    ) -> DarkAccentSwitchMetrics {
        let (br, bg, bb) = parseHexRgb(preset.borderStrong)
        let (er, eg, eb) = parseHexRgb(preset.bgElevated)

        var yellow = 0
        var skyCyan = 0
        var rightDark = 0
        var leftBright = 0
        var borderStrong = 0
        var elevated = 0
        let bpr = width * 4

        for y in 0..<height {
            let row = y * bpr
            for x in 0..<width {
                let off = row + x * 4
                let r = Int(pixels[off])
                let g = Int(pixels[off + 1])
                let b = Int(pixels[off + 2])
                let rf = Double(r) / 255.0
                let gf = Double(g) / 255.0
                let bf = Double(b) / 255.0
                let lum = 0.2126 * rf + 0.7152 * gf + 0.0722 * bf

                if rf > 0.85 && gf > 0.70 && bf < 0.20 {
                    yellow += 1
                }
                if rf < 0.35 && gf > 0.60 && bf > 0.85 {
                    skyCyan += 1
                }
                let inVertBand = y >= (height / 2 - 18) && y <= (height / 2 + 18)
                if inVertBand && x >= (width / 2 + 2) && x <= (width / 2 + 34) && lum < 0.12 {
                    rightDark += 1
                }
                if inVertBand && x >= (width / 2 - 34) && x <= (width / 2 - 2) && lum > 0.75 {
                    leftBright += 1
                }
                if abs(r - br) <= 28 && abs(g - bg) <= 28 && abs(b - bb) <= 28 {
                    borderStrong += 1
                }
                if abs(r - er) <= 18 && abs(g - eg) <= 18 && abs(b - eb) <= 18 {
                    elevated += 1
                }
            }
        }
        return DarkAccentSwitchMetrics(
            yellowAccentPixels: yellow,
            skyCyanAccentPixels: skyCyan,
            rightHalfDarkThumbPixels: rightDark,
            leftHalfBrightThumbPixels: leftBright,
            borderStrongPixels: borderStrong,
            elevatedTrackPixels: elevated
        )
    }

    private func decodeCompositeControlSurfaceDocument(theme: FerroThemeTokensDTO) throws -> FerroIrDocument {
        let json = """
        {
          "schema_version": 1,
          "renderer": "swiftui-ir",
          "contract_id": "@ferro/renderer@1",
          "title": "FerroDisk · \(theme.name)",
          "theme": {
            "id": "\(theme.id)",
            "name": "\(theme.name)",
            "is_dark": \(theme.isDark ? "true" : "false"),
            "bg_canvas": "\(theme.bgCanvas)",
            "bg_surface": "\(theme.bgSurface)",
            "bg_elevated": "\(theme.bgElevated)",
            "border_subtle": "\(theme.borderSubtle)",
            "border_strong": "\(theme.borderStrong)",
            "text_primary": "\(theme.textPrimary)",
            "text_secondary": "\(theme.textSecondary)",
            "text_muted": "\(theme.textMuted)",
            "accent": "\(theme.accent)",
            "accent_fg": "\(theme.accentFg)",
            "success": "\(theme.success)",
            "warning": "\(theme.warning)",
            "danger": "\(theme.danger)",
            "font_display": "Syne",
            "font_sans": "SF Pro",
            "font_mono": "IBM Plex Mono"
          },
          "nodes": [
            {
              "kind": "toolbar",
              "id": "tb_theme",
              "items": [
                {"kind": "text", "content": "\(theme.name) Surface", "variant": "heading"},
                {"kind": "badge", "label": "Ready", "badge_kind": "status"}
              ]
            },
            {
              "kind": "stack",
              "gap": 14,
              "horizontal": false,
              "children": [
                {
                  "kind": "picker",
                  "id": "pk_large_cat",
                  "label": "Category",
                  "selected": "models",
                  "action_id": "large_cat",
                  "disabled": false,
                  "style": "segmented",
                  "options": [
                    {"value": "all", "label": "All"},
                    {"value": "video", "label": "Video"},
                    {"value": "archives", "label": "Archives"},
                    {"value": "images", "label": "Disk Images"},
                    {"value": "models", "label": "Models"},
                    {"value": "packages", "label": "Packages"}
                  ]
                },
                {
                  "kind": "stack",
                  "gap": 16,
                  "horizontal": true,
                  "children": [
                    {"kind": "progress", "id": "pr_scan", "label": "Radar Scan", "value": 76, "max_value": 100, "percent": 76, "style": "linear", "detail": "Scanning Large Files"},
                    {"kind": "progress", "id": "pr_ring", "label": "Disk Usage", "value": 68, "max_value": 100, "percent": 68, "style": "radial", "detail": "Active volume"}
                  ]
                },
                {"kind": "toggle", "id": "tg_dev", "label": "Developer Caches", "action_id": "dev_caches", "checked": true, "protected_lock": false},
                {"kind": "toggle", "id": "tg_trash", "label": "Trash", "action_id": "trash", "checked": false, "protected_lock": false}
              ]
            }
          ],
          "slots": []
        }
        """
        return try JSONDecoder().decode(FerroIrDocument.self, from: Data(json.utf8))
    }

    // MARK: - 12. `Helms` & `Paper` Full-Surface + `ThemedSwitch` Pixel Contrast (Completing All 6 Themes)

    @MainActor
    func testHelmsAndPaperFullControlSurfaceAndThemedSwitchPixelContrast() throws {
        // Confirm complete 6-theme coverage across the suite.
        XCTAssertEqual(
            FerroThemeTokensDTO.allPresets.map(\.id),
            ["ferro", "ferro-light", "obsidian", "paper", "helms", "high-contrast"]
        )

        let helms = FerroThemeTokensDTO.helms
        let paper = FerroThemeTokensDTO.paper

        // 1. WCAG 2.1 contrast assertions for Helms and Paper.
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(helms.textPrimary, helms.bgCanvas), 16.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(helms.textPrimary, helms.bgSurface), 15.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(helms.textSecondary, helms.bgSurface), 8.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(helms.textMuted, helms.bgSurface), 4.5)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(helms.accentFg, helms.accent), 7.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(helms.accent, helms.bgCanvas), 7.0)

        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(paper.textPrimary, paper.bgCanvas), 16.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(paper.textPrimary, paper.bgSurface), 17.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(paper.textSecondary, paper.bgSurface), 7.0)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(paper.textMuted, paper.bgSurface), 4.5)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(paper.accentFg, paper.accent), 6.5)
        XCTAssertGreaterThanOrEqual(FerroThemeTokensDTO.wcagContrastRatio(paper.accent, paper.bgSurface), 6.5)

        // 2. `ThemedSwitch` ON vs OFF pixel verification for Helms (#60a5fa sky-blue + #07101f dark thumb)
        // and Paper (#1d4ed8 cobalt + #ffffff white thumb).
        for preset in [helms, paper] {
            let theme = FerroTheme(from: preset)
            let onView = ZStack {
                theme.surface
                ThemedSwitch(isOn: true) { _ in }
            }
            .frame(width: 80, height: 44)
            .ferroTheme(theme)

            let offView = ZStack {
                theme.surface
                ThemedSwitch(isOn: false) { _ in }
            }
            .frame(width: 80, height: 44)
            .ferroTheme(theme)

            let onRenderer = ImageRenderer(content: onView)
            onRenderer.scale = 2.0
            let offRenderer = ImageRenderer(content: offView)
            offRenderer.scale = 2.0

            guard let onImg = onRenderer.cgImage, let offImg = offRenderer.cgImage else {
                return XCTFail("ImageRenderer produced nil CGImage for \(preset.id) ThemedSwitch")
            }

            let onPixels = try decodeRgbaPixels(onImg)
            let offPixels = try decodeRgbaPixels(offImg)
            let (br, bg, bb) = parseHexRgb(preset.borderStrong)
            let (er, eg, eb) = parseHexRgb(preset.bgElevated)

            func scanSwitch(_ px: [UInt8], width: Int, height: Int) -> (helmsBlue: Int, paperCobalt: Int, rightDark: Int, rightBright: Int, leftBright: Int, border: Int, elevated: Int) {
                var hb = 0, pc = 0, rd = 0, rb = 0, lb = 0, bd = 0, el = 0
                let bpr = width * 4
                for y in 0..<height {
                    let row = y * bpr
                    for x in 0..<width {
                        let off = row + x * 4
                        let r = Int(px[off]), g = Int(px[off + 1]), b = Int(px[off + 2])
                        let rf = Double(r) / 255.0, gf = Double(g) / 255.0, bf = Double(b) / 255.0
                        let lum = 0.2126 * rf + 0.7152 * gf + 0.0722 * bf

                        if rf > 0.28 && rf < 0.52 && gf > 0.55 && bf > 0.85 { hb += 1 }
                        if bf > 0.65 && rf < 0.32 && gf < 0.55 { pc += 1 }

                        let inVertBand = y >= (height / 2 - 18) && y <= (height / 2 + 18)
                        if inVertBand && x >= (width / 2 + 2) && x <= (width / 2 + 34) {
                            if lum < 0.12 { rd += 1 }
                            if lum > 0.90 { rb += 1 }
                        }
                        if inVertBand && x >= (width / 2 - 34) && x <= (width / 2 - 2) && lum > 0.75 {
                            lb += 1
                        }
                        if abs(r - br) <= 28 && abs(g - bg) <= 28 && abs(b - bb) <= 28 { bd += 1 }
                        if abs(r - er) <= 18 && abs(g - eg) <= 18 && abs(b - eb) <= 18 { el += 1 }
                    }
                }
                return (hb, pc, rd, rb, lb, bd, el)
            }

            let onS = scanSwitch(onPixels, width: onImg.width, height: onImg.height)
            let offS = scanSwitch(offPixels, width: offImg.width, height: offImg.height)

            if preset.id == "helms" {
                XCTAssertGreaterThanOrEqual(onS.helmsBlue, 600, "Helms ON switch must render #60a5fa accent (got \(onS.helmsBlue))")
                XCTAssertGreaterThanOrEqual(onS.rightDark, 250, "Helms ON switch must render #07101f dark right thumb (got \(onS.rightDark))")
                XCTAssertLessThan(offS.helmsBlue, 15)
                XCTAssertGreaterThanOrEqual(offS.leftBright, 250)
            } else {
                XCTAssertGreaterThanOrEqual(onS.paperCobalt, 600, "Paper ON switch must render #1d4ed8 cobalt accent (got \(onS.paperCobalt))")
                XCTAssertGreaterThanOrEqual(onS.rightBright, 250, "Paper ON switch must render pure-white right thumb (got \(onS.rightBright))")
                XCTAssertLessThan(offS.paperCobalt, 15)
            }
            XCTAssertGreaterThanOrEqual(offS.border, 120)
            XCTAssertGreaterThanOrEqual(offS.elevated, 300)

            var diff = 0
            for idx in stride(from: 0, to: onPixels.count, by: 4) {
                let d = abs(Int(onPixels[idx]) - Int(offPixels[idx]))
                    + abs(Int(onPixels[idx + 1]) - Int(offPixels[idx + 1]))
                    + abs(Int(onPixels[idx + 2]) - Int(offPixels[idx + 2]))
                if d > 45 { diff += 1 }
            }
            XCTAssertGreaterThanOrEqual(diff, 1200, "\(preset.id) ON vs OFF ThemedSwitch must unmistakably diverge (got \(diff) px)")
        }

        // 3. Full composite surface (`FerroIrChipGroup` + linear & radial `Progress` + `ThemedSwitch` ON/OFF)
        // under both Helms and Paper.
        for preset in [helms, paper] {
            let doc = try decodeCompositeControlSurfaceDocument(theme: preset)
            let renderer = ImageRenderer(content: FerroIrDocumentView(document: doc).frame(width: 860, height: 460))
            renderer.scale = 1.0
            guard let img = renderer.cgImage else {
                return XCTFail("ImageRenderer produced nil CGImage for \(preset.id) composite surface")
            }

            let pixels = try decodeRgbaPixels(img)
            let w = img.width
            let h = img.height
            let cOff = max(0, h - 20) * (w * 4) + max(0, w - 20) * 4
            let canvasLum = 0.2126 * (Double(pixels[cOff]) / 255.0)
                + 0.7152 * (Double(pixels[cOff + 1]) / 255.0)
                + 0.0722 * (Double(pixels[cOff + 2]) / 255.0)

            var brightText = 0
            var darkInk = 0
            var helmsBlue = 0
            var paperCobalt = 0
            var yellowLeak = 0
            var crimsonLeak = 0

            for idx in stride(from: 0, to: pixels.count, by: 4) {
                let r = Double(pixels[idx]) / 255.0
                let g = Double(pixels[idx + 1]) / 255.0
                let b = Double(pixels[idx + 2]) / 255.0
                let lum = 0.2126 * r + 0.7152 * g + 0.0722 * b

                if lum > 0.65 && abs(r - g) < 0.20 && abs(g - b) < 0.20 { brightText += 1 }
                if lum < 0.35 && abs(r - g) < 0.15 && abs(g - b) < 0.15 { darkInk += 1 }
                if r > 0.28 && r < 0.52 && g > 0.55 && b > 0.85 { helmsBlue += 1 }
                if b > 0.65 && r < 0.32 && g < 0.55 { paperCobalt += 1 }
                if r > 0.85 && g > 0.70 && b < 0.20 { yellowLeak += 1 }
                if r > 0.65 && g < 0.30 && b < 0.30 { crimsonLeak += 1 }
            }

            if preset.id == "helms" {
                XCTAssertLessThan(canvasLum, 0.08, "Helms canvas must stay deep navy (got \(canvasLum))")
                XCTAssertGreaterThanOrEqual(brightText, 350, "Helms must render crisp bright typography")
                XCTAssertGreaterThanOrEqual(helmsBlue, 600, "Helms must render #60a5fa accents across controls (got \(helmsBlue))")
                XCTAssertLessThan(yellowLeak, 50)
                XCTAssertLessThan(crimsonLeak, 50)
            } else {
                XCTAssertGreaterThan(canvasLum, 0.90, "Paper canvas must stay bright light (got \(canvasLum))")
                XCTAssertGreaterThanOrEqual(darkInk, 300, "Paper must render crisp dark typography")
                XCTAssertGreaterThanOrEqual(paperCobalt, 600, "Paper must render #1d4ed8 cobalt accents across controls (got \(paperCobalt))")
                XCTAssertLessThan(yellowLeak, 50)
                XCTAssertLessThan(crimsonLeak, 50)
            }
        }
    }

    // MARK: - 13. Static Architecture Guard (Zero Canvas / drawingGroup / TimelineView / WebKit / Native Controls / Leaked Strings)

    func testStaticArchitectureGuardZeroForbiddenPrimitivesAndZeroLeakedStrings() throws {
        let thisFile = URL(fileURLWithPath: #filePath)
        let pkgRoot = thisFile
            .deletingLastPathComponent() // FerroPluggerSwiftUITests
            .deletingLastPathComponent() // Tests
            .deletingLastPathComponent() // macos-swiftui
        let sourcesDir = pkgRoot.appendingPathComponent("Sources/FerroPluggerSwiftUI")
        let guardedFiles = [
            sourcesDir.appendingPathComponent("FerroThemeEnvironment.swift"),
            sourcesDir.appendingPathComponent("FerroIrView.swift"),
        ]

        let forbiddenPatterns: [(String, String)] = [
            ("Canvas", #"\bCanvas\s*(\(|\{)"#),
            ("drawingGroup", #"\.drawingGroup\s*\("#),
            ("TimelineView", #"\bTimelineView\s*(\(|\{)"#),
            ("WebKit", #"\b(WebKit|WKWebView)\b"#),
            ("NativeToggle", #"\bToggle\s*(\(|\{)"#),
            ("NativePicker", #"\bPicker\s*(\(|\{)"#),
            ("NativeMenu", #"\bMenu\s*(\(|\{)|\bNSMenu\b"#),
            ("NSColor", #"\bNSColor\b"#),
            ("MacOsDoubleDimDisabled", #"\.disabled\s*\("#),
            ("HardcodedColor", #"\bColor\.(red|blue|green|orange|yellow|purple|pink|gray|black|white|primary|secondary|accentColor)\b"#),
        ]

        for url in guardedFiles {
            let text = try String(contentsOf: url, encoding: .utf8)
            for (lineIdx, rawLine) in text.components(separatedBy: .newlines).enumerated() {
                let trimmed = rawLine.trimmingCharacters(in: .whitespaces)
                if trimmed.hasPrefix("//") { continue }
                let code = trimmed.components(separatedBy: "//").first ?? trimmed
                for (name, pattern) in forbiddenPatterns {
                    let regex = try NSRegularExpression(pattern: pattern)
                    let range = NSRange(code.startIndex..<code.endIndex, in: code)
                    XCTAssertNil(
                        regex.firstMatch(in: code, range: range),
                        "\(url.lastPathComponent):\(lineIdx + 1) violated \(name) architecture guard: \(trimmed)"
                    )
                }
            }
        }
    }

    // MARK: - 14. Disabled Buttons & State-Honest Empty `Activity` Ledger Across Dark & Light Themes

    @MainActor
    func testDisabledButtonsAndStateHonestEmptyLedgerAcrossDarkAndLightThemes() throws {
        let presets: [FerroThemeTokensDTO] = [.ferro, .ferroLight, .obsidian, .paper, .highContrast]

        for preset in presets {
            let theme = FerroTheme(from: preset)
            let minDisabledRatio: Double = preset.id == "high-contrast" ? 7.0 : 4.5

            // 1. Disabled control foreground (`textMuted`) over flat `bgSurface` must preserve `@ferro/theme@1` legibility.
            let mutedOnSurface = FerroThemeTokensDTO.wcagContrastRatio(preset.textMuted, preset.bgSurface)
            XCTAssertGreaterThanOrEqual(
                mutedOnSurface, minDisabledRatio,
                "\(preset.id) disabled button textMuted on bgSurface ratio \(mutedOnSurface) < \(minDisabledRatio)"
            )

            // 2. Compare enabled Primary CTA vs disabled Primary CTA (zero accent fill when disabled!).
            let enabledNode = try JSONDecoder().decode(
                FerroIrNode.self,
                from: Data(#"{"kind":"button","id":"btn_enabled","label":"Export File…","tone":"primary","action_id":"export_ledger","disabled":false}"#.utf8)
            )
            let disabledNode = try JSONDecoder().decode(
                FerroIrNode.self,
                from: Data(#"{"kind":"button","id":"btn_disabled","label":"Export File…","tone":"primary","action_id":"export_ledger","disabled":true}"#.utf8)
            )

            let enabledRenderer = ImageRenderer(
                content: ZStack { theme.canvas; FerroIrView(node: enabledNode) }
                    .frame(width: 150, height: 48)
                    .ferroTheme(theme)
            )
            enabledRenderer.scale = 2.0

            let disabledRenderer = ImageRenderer(
                content: ZStack { theme.canvas; FerroIrView(node: disabledNode) }
                    .frame(width: 150, height: 48)
                    .ferroTheme(theme)
            )
            disabledRenderer.scale = 2.0

            guard let enabledImg = enabledRenderer.cgImage, let disabledImg = disabledRenderer.cgImage else {
                return XCTFail("ImageRenderer returned nil CGImage for button comparison on \(preset.id)")
            }

            let enPx = try decodeRgbaPixels(enabledImg)
            let disPx = try decodeRgbaPixels(disabledImg)
            let (ar, ag, ab) = parseHexRgb(preset.accent)
            let (mr, mg, mb) = parseHexRgb(preset.textMuted)

            var enabledAccentPx = 0
            var disabledAccentPx = 0
            var disabledMutedTextPx = 0
            var diffPx = 0

            for idx in stride(from: 0, to: enPx.count, by: 4) {
                let er = Int(enPx[idx]), eg = Int(enPx[idx + 1]), eb = Int(enPx[idx + 2])
                let dr = Int(disPx[idx]), dg = Int(disPx[idx + 1]), db = Int(disPx[idx + 2])

                if abs(er - ar) <= 24 && abs(eg - ag) <= 24 && abs(eb - ab) <= 24 {
                    enabledAccentPx += 1
                }
                if abs(dr - ar) <= 24 && abs(dg - ag) <= 24 && abs(db - ab) <= 24 {
                    disabledAccentPx += 1
                }
                if abs(dr - mr) <= 32 && abs(dg - mg) <= 32 && abs(db - mb) <= 32 {
                    disabledMutedTextPx += 1
                }
                if abs(er - dr) + abs(eg - dg) + abs(eb - db) > 45 {
                    diffPx += 1
                }
            }

            XCTAssertGreaterThanOrEqual(
                enabledAccentPx, 1500,
                "\(preset.id) enabled primary button must render strong theme.accent fill (got \(enabledAccentPx))"
            )
            XCTAssertLessThan(
                disabledAccentPx, 20,
                "\(preset.id) disabled button must NOT leak active accent fill (got \(disabledAccentPx))"
            )
            XCTAssertGreaterThanOrEqual(
                disabledMutedTextPx, 180,
                "\(preset.id) disabled button must keep legible textMuted label pixels (got \(disabledMutedTextPx))"
            )
            XCTAssertGreaterThanOrEqual(
                diffPx, 2000,
                "\(preset.id) enabled vs disabled button snapshots must unmistakably differ (got \(diffPx))"
            )

            // 3. Decode & render full state-honest empty `Activity` ledger surface.
            let emptyLedgerJson = """
            {
              "schema_version": 1,
              "renderer": "swiftui-ir",
              "contract_id": "@ferro/renderer@1",
              "title": "FerroDisk · Audit Timeline",
              "theme": {
                "id": "\(preset.id)",
                "name": "\(preset.name)",
                "is_dark": \(preset.isDark ? "true" : "false"),
                "bg_canvas": "\(preset.bgCanvas)",
                "bg_surface": "\(preset.bgSurface)",
                "bg_elevated": "\(preset.bgElevated)",
                "border_subtle": "\(preset.borderSubtle)",
                "border_strong": "\(preset.borderStrong)",
                "text_primary": "\(preset.textPrimary)",
                "text_secondary": "\(preset.textSecondary)",
                "text_muted": "\(preset.textMuted)",
                "accent": "\(preset.accent)",
                "accent_fg": "\(preset.accentFg)",
                "success": "\(preset.success)",
                "warning": "\(preset.warning)",
                "danger": "\(preset.danger)",
                "font_display": "Syne",
                "font_sans": "SF Pro",
                "font_mono": "IBM Plex Mono"
              },
              "nodes": [
                {
                  "kind": "toolbar",
                  "id": "tb_activity",
                  "items": [
                    {"kind": "text", "content": "Audit Timeline", "variant": "heading"},
                    {"kind": "button", "id": "btn_copy_ledger", "label": "Copy Ledger", "tone": "secondary", "action_id": "copy_ledger", "disabled": true},
                    {"kind": "button", "id": "btn_export_ledger", "label": "Export File…", "tone": "secondary", "action_id": "export_ledger", "disabled": true}
                  ]
                },
                {
                  "kind": "stack",
                  "gap": 12,
                  "horizontal": false,
                  "children": [
                    {"kind": "status_banner", "tone": "info", "message": "No verified receipts yet. Run Dry Run or Cleanup in Storage to log a receipt."},
                    {"kind": "button", "id": "btn_go_cleanup", "label": "Go to Deep Cleanup", "tone": "secondary", "action_id": "nav_storage_cleanup", "disabled": false}
                  ]
                }
              ],
              "slots": []
            }
            """
            let doc = try JSONDecoder().decode(FerroIrDocument.self, from: Data(emptyLedgerJson.utf8))
            guard case .toolbar(let tb) = doc.nodes[0] else {
                return XCTFail("Expected Activity toolbar")
            }
            let toolbarButtons = tb.items.compactMap { item -> FerroButtonNode? in
                if case .button(let b) = item { return b }
                return nil
            }
            XCTAssertEqual(toolbarButtons.count, 2)
            XCTAssertTrue(toolbarButtons.allSatisfy(\.disabled), "Empty Activity export buttons must be disabled")

            let pageRenderer = ImageRenderer(content: FerroIrDocumentView(document: doc).frame(width: 760, height: 240))
            pageRenderer.scale = 1.0
            guard let pageImg = pageRenderer.cgImage else {
                return XCTFail("ImageRenderer produced nil CGImage for empty Activity ledger on \(preset.id)")
            }
            XCTAssertGreaterThanOrEqual(pageImg.width, 720)
            XCTAssertGreaterThanOrEqual(pageImg.height, 220)
            let canvasLum = try sampleBottomRightLuminance(pageImg)
            if preset.isDark {
                XCTAssertLessThan(canvasLum, 0.10, "\(preset.id) empty ledger canvas must stay dark (got \(canvasLum))")
            } else {
                XCTAssertGreaterThan(canvasLum, 0.90, "\(preset.id) empty ledger canvas must stay bright (got \(canvasLum))")
            }
        }
    }

    private func findStatusBanner(in doc: FerroIrDocument) -> FerroStatusBannerNode? {
        for node in doc.nodes {
            if case .splitPane(let sp) = node {
                for child in sp.center {
                    if case .statusBanner(let sb) = child { return sb }
                }
            }
        }
        return nil
    }

    private func findButton(id: String, in doc: FerroIrDocument) -> FerroButtonNode? {
        for node in doc.nodes {
            if case .splitPane(let sp) = node {
                for child in sp.center {
                    if case .button(let b) = child, b.id == id { return b }
                }
            }
        }
        return nil
    }

    private func findToolbarStatusBadge(in doc: FerroIrDocument) -> FerroBadgeNode? {
        for node in doc.nodes {
            if case .toolbar(let tb) = node {
                for item in tb.items {
                    if case .badge(let bg) = item { return bg }
                }
            }
        }
        return nil
    }

    private func findListRow(id: String, in doc: FerroIrDocument) -> FerroListRowNode? {
        for node in doc.nodes {
            if case .splitPane(let sp) = node {
                for child in sp.center {
                    if case .listRow(let row) = child, row.id == id { return row }
                }
            }
        }
        return nil
    }

    private func findPicker(id: String, in doc: FerroIrDocument) -> FerroPickerNode? {
        for node in doc.nodes {
            if case .splitPane(let sp) = node {
                for child in sp.center {
                    if case .picker(let pk) = child, pk.id == id { return pk }
                }
            }
        }
        return nil
    }

    private func findCustom(id: String, in doc: FerroIrDocument) -> FerroCustomNode? {
        for node in doc.nodes {
            if case .splitPane(let sp) = node {
                for child in sp.center {
                    if case .custom(let cu) = child, cu.id == id { return cu }
                }
            }
        }
        return nil
    }
}
