import AppKit
import Foundation

struct FerroPreferences: Codable, Sendable, Equatable {
    enum Mode: String, Codable { case system, dark, light, highContrast = "high-contrast" }
    enum Density: String, Codable { case compact, comfortable, touch }
    enum Motion: String, Codable { case system, reduced, full }

    let schema_version: UInt
    var theme: String
    let mode: Mode
    let density: Density
    let motion: Motion
    let revision: UInt64

    static let fallback = Self(schema_version: 1, theme: "ferro", mode: .system,
                               density: .comfortable, motion: .system, revision: 0)
}

struct FerroSystemAppearance: Codable, Sendable, Equatable {
    let dark: Bool
    let highContrast: Bool
    let reduceMotion: Bool

    enum CodingKeys: String, CodingKey {
        case dark
        case highContrast = "high_contrast"
        case reduceMotion = "reduce_motion"
    }

    @MainActor static var current: Self {
        let workspace = NSWorkspace.shared
        // A window's preferredColorScheme can reflect the last IR document.
        // Read the application appearance independently to avoid feedback.
        return Self(dark: NSApplication.shared.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua,
                    highContrast: workspace.accessibilityDisplayShouldIncreaseContrast,
                    reduceMotion: workspace.accessibilityDisplayShouldReduceMotion)
    }
}

struct FerroAppearanceInput: Sendable, Equatable {
    private struct Message: Encodable {
        let schema_version = 1
        let request_id = UUID().uuidString
        let preferences: FerroPreferences
        let system: FerroSystemAppearance
        let package: FerroInstalledTheme?
    }

    let preferences: FerroPreferences
    let system: FerroSystemAppearance
    let package: FerroInstalledTheme?

    func bridgeCommand() throws -> FerroBridgeCommand {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        let message = Message(preferences: preferences, system: system, package: package)
        let payload = String(decoding: try encoder.encode(message), as: UTF8.self)
        return FerroBridgeCommand(op: "sys_sync", syncKind: "sys_sync.appearance", payload: payload)
    }
}

/// Read-only source. Reopening by path sees atomic renames, late installs and removals.
struct FerroAppearanceSource: Sendable {
    let directory: URL

    static func configured(environment: [String: String], home: URL) -> Self? {
        guard environment["FERRO_SHARED_APPEARANCE"] == "1" else { return nil }
        if let override = environment["FERRO_THEME_HOME"], !override.isEmpty {
            guard override.hasPrefix("/") else { return nil }
            return Self(directory: URL(fileURLWithPath: override, isDirectory: true))
        }
        return Self(directory: home.appendingPathComponent(".config/ferro/ui/theme"))
    }

    func read(system: FerroSystemAppearance) -> FerroAppearanceInput {
        guard let data = bytes(directory.appendingPathComponent("appearance.json"), limit: 16_384),
              AppearanceJSON.matches(data, fields: 6),
              var prefs = try? JSONDecoder().decode(FerroPreferences.self, from: data),
              prefs.schema_version == 1 else {
            return FerroAppearanceInput(preferences: .fallback, system: system, package: nil)
        }
        if FerroBase(rawValue: prefs.theme) != nil {
            return FerroAppearanceInput(preferences: prefs, system: system, package: nil)
        }
        guard let match = prefs.theme.wholeMatch(of: /([a-z0-9-]+)\.([a-z0-9-]{1,64})/) else {
            return FerroAppearanceInput(preferences: .fallback, system: system, package: nil)
        }
        let themes = directory.appendingPathComponent("themes")
        let file = themes.appendingPathComponent(prefs.theme + ".ferro-theme.json")
        guard (try? themes.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink) == false,
              let raw = bytes(file, limit: 262_144),
              let package = FerroInstalledTheme(author: String(match.1), slug: String(match.2), data: raw) else {
            prefs.theme = "ferro"
            return FerroAppearanceInput(preferences: prefs, system: system, package: nil)
        }
        return FerroAppearanceInput(preferences: prefs, system: system, package: package)
    }

    private func bytes(_ file: URL, limit: Int) -> Data? {
        guard let info = try? file.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey]),
              info.isRegularFile == true, info.isSymbolicLink == false,
              let size = info.fileSize, size <= limit,
              let handle = try? FileHandle(forReadingFrom: file) else { return nil }
        defer { try? handle.close() }
        guard let data = try? handle.read(upToCount: limit + 1), data.count == size else { return nil }
        return data
    }
}
