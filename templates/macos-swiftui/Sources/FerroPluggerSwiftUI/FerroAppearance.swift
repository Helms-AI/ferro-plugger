import AppKit
import Foundation
import os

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
        let content_revision: UInt64
    }

    let preferences: FerroPreferences
    let system: FerroSystemAppearance
    let package: FerroInstalledTheme?
    let snapshot: FerroThemeSnapshot?
    let css: String?

    func bridgeCommand() throws -> FerroBridgeCommand {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        let message = Message(preferences: preferences, system: system, package: package,
                              content_revision: snapshot?.content_revision ?? 0)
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

    private struct Cache {
        var request: FerroEngineRequest?
        var resolved: FerroAppearanceInput?
        var revision: UInt64 = 0
    }

    private let cache = OSAllocatedUnfairLock(initialState: Cache())

    func read(system: FerroSystemAppearance) -> FerroAppearanceInput {
        let prefs = bytes(directory.appendingPathComponent("appearance.json"), limit: 16_384) ?? Data()
        let request = FerroEngineRequest(preferences: prefs, package: installedBytes(for: prefs), system: system)
        return cache.withLock { state in
            if state.request == request, let resolved = state.resolved { return resolved }
            let revision = state.revision + (state.request?.package == request.package ? 0 : 1)
            guard let result = try? request.resolve(revision: revision) else {
                return FerroAppearanceInput(preferences: .fallback, system: system, package: nil,
                                            snapshot: nil, css: nil)
            }
            state = Cache(request: request, resolved: result, revision: revision)
            return result
        }
    }

    private func installedBytes(for data: Data) -> Data {
        // Restrict file lookup to a single safe leaf. Only the Ferro engine
        // parses preferences and decides whether this file is acceptable.
        struct Locator: Decodable { let theme: String }
        let themes = directory.appendingPathComponent("themes")
        guard let id = try? JSONDecoder().decode(Locator.self, from: data).theme,
              id.wholeMatch(of: /[a-z0-9-]+\.[a-z0-9-]+/) != nil,
              (try? themes.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink) == false
        else { return Data() }
        return bytes(themes.appendingPathComponent(id + ".ferro-theme.json"), limit: 262_144) ?? Data()
    }

    private func bytes(_ file: URL, limit: Int) -> Data? {
        guard let info = try? file.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey]),
              info.isRegularFile == true, info.isSymbolicLink == false,
              let size = info.fileSize, size <= limit,
              let handle = try? FileHandle(forReadingFrom: file) else { return nil }
        defer { try? handle.close() }
        guard let data = try? handle.read(upToCount: limit + 1), data.count == size,
              !data.contains(0x1e), !data.contains(0) else { return nil }
        return data
    }
}
