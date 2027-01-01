import Foundation

/// The original source is released to consumers only after the engine
/// accepts the entire package and binds its slug to the requested author.
struct FerroInstalledTheme: Encodable, Equatable, Sendable {
    let author: String
    let slug: String
    let json: String
}

/// Native fields consumed by the SwiftUI renderer from emit_theme_snapshot_json.
struct FerroThemeSnapshot: Decodable, Equatable, Sendable {
    struct Tokens: Decodable, Equatable, Sendable {
        let bg_canvas, bg_surface, bg_elevated, border_subtle, border_strong: String
        let text_primary, text_secondary, text_muted, accent, accent_fg: String
        let success, warning, danger, focus_ring: String
        let font_display, font_sans, font_mono: String
        let radius_sm, space_xs, space_sm, space_md, space_lg, space_xl: CGFloat
        let atom_button_radius_px, atom_input_radius_px, atom_badge_radius_px: CGFloat
    }

    let schema_version: Int
    let contract_id, id, name: String
    let mode: FerroPreferences.Mode
    let reduced_motion: Bool
    let revision, content_revision: UInt64
    let tokens: Tokens

    var theme: FerroTheme {
        let ir = FerroThemeTokensDTO(
            id: id, name: name, isDark: mode != .light,
            bgCanvas: tokens.bg_canvas, bgSurface: tokens.bg_surface, bgElevated: tokens.bg_elevated,
            borderSubtle: tokens.border_subtle, borderStrong: tokens.border_strong,
            textPrimary: tokens.text_primary, textSecondary: tokens.text_secondary, textMuted: tokens.text_muted,
            accent: tokens.accent, accentFg: tokens.accent_fg, success: tokens.success,
            warning: tokens.warning, danger: tokens.danger, fontDisplay: tokens.font_display,
            fontSans: tokens.font_sans, fontMono: tokens.font_mono, radiusSm: tokens.radius_sm
        )
        return FerroTheme(from: ir, snapshot: self)
    }
}

struct FerroEngineRequest: Equatable, Sendable {
    let preferences: Data
    let package: Data
    let system: FerroSystemAppearance

    private struct Reply: Decodable {
        let preferences: FerroPreferences
        let snapshot: FerroThemeSnapshot
    }

    /// Raw files travel over stdin only. The single-use helper links the
    /// locked Ferro package and receives no filenames or network configuration.
    func resolve(revision: UInt64) throws -> FerroAppearanceInput {
        guard let binary = Bundle.module.url(forResource: "ferro-theme-host", withExtension: nil) else {
            throw CocoaError(.fileNoSuchFile)
        }
        let process = Process()
        process.executableURL = binary
        process.arguments = [system.dark, system.highContrast, system.reduceMotion].map { $0 ? "1" : "0" }
            + [String(revision)]
        process.environment = [:]
        let input = Pipe()
        let output = Pipe()
        process.standardInput = input
        process.standardOutput = output
        process.standardError = FileHandle.nullDevice
        try process.run()
        defer { if process.isRunning { process.terminate() } }
        let writer = input.fileHandleForWriting
        // 0x1e separates two complete JSON records, including pretty-printed files.
        try writer.write(contentsOf: preferences)
        try writer.write(contentsOf: Data([0x1e]))
        try writer.write(contentsOf: package)
        try writer.close()
        let result = try output.fileHandleForReading.readToEnd() ?? Data()
        process.waitUntilExit()
        let records = result.split(separator: 0x1e, maxSplits: 1)
        guard records.count == 2, let css = String(data: records[1], encoding: .utf8) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        let reply = try JSONDecoder().decode(Reply.self, from: records[0])
        let snapshot = reply.snapshot
        guard process.terminationStatus == 0, snapshot.schema_version == 1,
              snapshot.contract_id == "@ferro/theme@2", snapshot.revision == reply.preferences.revision
        else { throw CocoaError(.fileReadCorruptFile) }

        var prefs = reply.preferences
        var installed: FerroInstalledTheme?
        let parts = prefs.theme.split(separator: ".")
        if parts.count == 2 {
            // Only a validated, identity-matched package gets the host revision,
            // even if the requested variant needs the engine's built-in fallback.
            if snapshot.content_revision == revision, let json = String(data: package, encoding: .utf8) {
                installed = FerroInstalledTheme(author: String(parts[0]), slug: String(parts[1]), json: json)
            } else {
                prefs.theme = "ferro"
            }
        }
        return FerroAppearanceInput(preferences: prefs, system: system, package: installed,
                                    snapshot: snapshot, css: css)
    }
}
