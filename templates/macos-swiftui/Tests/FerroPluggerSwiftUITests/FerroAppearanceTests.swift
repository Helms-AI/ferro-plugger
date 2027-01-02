import Foundation
import SwiftUI
import WebKit
import XCTest
@testable import FerroPluggerSwiftUI

final class FerroAppearanceTests: XCTestCase {
    func testNativeFallbackUsesSystemColorsUntilTheEngineRenders() {
        XCTAssertEqual(FerroTheme.defaultFerro.id, "system")
    }
}

private struct AppearanceFixture {
    let home = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    var preference: URL { home.appendingPathComponent("appearance.json") }
    var package: URL { home.appendingPathComponent("themes/ada.midnight.ferro-theme.json") }
    let system = FerroSystemAppearance(dark: true, highContrast: false, reduceMotion: true)
    let config = #"{"schema_version":1,"theme":"ada.midnight","mode":"system","density":"compact","motion":"full","revision":7}"#
    let json = #"""
    {"schema_version":1,"contract_id":"@ferro/theme-schema@1","id":"midnight","name":"Midnight","version":"1.0.0",
     "variants":[{"mode":"dark","base":"ferro","tokens":{"accent":"#1d4ed8","accent_fg":"#ffffff","radius_sm":6,
     "focus_ring":"{accent}","font_display":"A-Z Sans_2","chart_series_8":"{accent}","terminal_ansi_muted":"#bcbcbc",
     "space_xl":128,"dur_slow_ms":5000,"atom_button_radius_px":24}},{"mode":"light","base":"paper","tokens":{}}]}
    """#

    init() throws {
        try FileManager.default.createDirectory(at: package.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(config.utf8).write(to: preference, options: .atomic)
        try Data(json.utf8).write(to: package, options: .atomic)
    }
    func clean() { try? FileManager.default.removeItem(at: home) }
}

extension FerroAppearanceTests {
    @MainActor
    func testWaitingSurfaceUsesNativeColors() {
        XCTAssertTrue(FerroShellModel.defaultPosterHTML.contains("background: Canvas"))
        XCTAssertFalse(FerroShellModel.defaultPosterHTML.contains("#"))
    }

    func testOptInAndHomeOverride() throws {
        let f = try AppearanceFixture()
        defer { f.clean() }
        XCTAssertNil(FerroAppearanceSource.configured(environment: ["FERRO_THEME_HOME": f.home.path], home: f.home))
        let enabled = ["FERRO_SHARED_APPEARANCE": "1"]
        XCTAssertEqual(FerroAppearanceSource.configured(environment: enabled, home: f.home)?.directory.path,
                       f.home.path + "/.config/ferro/ui/theme")
        let env = ["FERRO_SHARED_APPEARANCE": "1", "FERRO_THEME_HOME": f.home.path]
        let source = try XCTUnwrap(FerroAppearanceSource.configured(environment: env, home: f.home))
        let input = source.read(system: f.system)
        XCTAssertEqual(input.preferences.density, .compact)
        XCTAssertEqual(input.preferences.motion, .full)
        XCTAssertEqual(input.preferences.mode, .system)
        XCTAssertEqual(input.preferences.revision, 7)
        XCTAssertEqual(input.package?.author, "ada")
        XCTAssertEqual(input.package?.slug, "midnight")
        XCTAssertEqual(input.package?.json, f.json)
        let command = try input.bridgeCommand()
        XCTAssertEqual(command.op, "sys_sync")
        XCTAssertEqual(command.syncKind, "sys_sync.appearance")
        let payload = try XCTUnwrap(command.payload)
        let decoded = try JSONDecoder().decode(BridgePayload.self, from: Data(payload.utf8))
        XCTAssertEqual(decoded.package.json, f.json)
        XCTAssertNotNil(UUID(uuidString: decoded.request_id))
        XCTAssertTrue(decoded.system.dark)
        XCTAssertTrue(decoded.system.reduceMotion)
        XCTAssertFalse(payload.contains(f.home.path))
    }

    private struct BridgePayload: Decodable {
        struct Package: Decodable { let json: String }
        let request_id: String
        let package: Package
        let system: FerroSystemAppearance
    }

    @MainActor
    func testShellCoalescesChangesAndTracksAtomicReplacementAndDeletion() throws {
        let f = try AppearanceFixture()
        defer { f.clean() }
        let source = FerroAppearanceSource(directory: f.home)
        let shell = FerroShellModel()
        let first = source.read(system: f.system)
        XCTAssertNotNil(shell.applyAppearance(first))
        XCTAssertNil(shell.applyAppearance(first))
        let contrast = FerroSystemAppearance(dark: false, highContrast: true, reduceMotion: false)
        XCTAssertNotNil(shell.applyAppearance(source.read(system: contrast)))
        XCTAssertEqual(shell.appearance?.system, contrast)
        let replacement = f.json.replacingOccurrences(of: "1d4ed8", with: "112233")
        try Data(replacement.utf8).write(to: f.package, options: .atomic)
        XCTAssertNotNil(shell.applyAppearance(source.read(system: contrast)))
        XCTAssertEqual(shell.appearance?.package?.json, replacement)
        XCTAssertEqual(shell.appearance?.snapshot?.content_revision, 2)
        XCTAssertEqual(shell.appearance?.snapshot?.revision, 7)
        try FileManager.default.removeItem(at: f.package)
        XCTAssertNotNil(shell.applyAppearance(source.read(system: contrast)))
        XCTAssertNil(shell.appearance?.package)
        XCTAssertEqual(shell.appearance?.preferences.theme, "ferro")
        XCTAssertEqual(shell.appearance?.preferences.revision, 7)
        let builtin = f.config.replacingOccurrences(of: "ada.midnight", with: "cobalt-light")
            .replacingOccurrences(of: "system", with: "light").replacingOccurrences(of: "7", with: "8")
        try Data(builtin.utf8).write(to: f.preference, options: .atomic)
        XCTAssertNotNil(shell.applyAppearance(source.read(system: contrast)))
        XCTAssertEqual(shell.appearance?.preferences.theme, "cobalt-light")
        XCTAssertEqual(shell.appearance?.preferences.mode, .light)
        XCTAssertEqual(shell.appearance?.preferences.revision, 8)
        try FileManager.default.removeItem(at: f.preference)
        XCTAssertNotNil(shell.applyAppearance(source.read(system: contrast)))
        XCTAssertEqual(shell.appearance?.preferences, .fallback)
    }

    func testInvalidPreferencesAndPackageNeverLeakIntoBridge() throws {
        let f = try AppearanceFixture()
        defer { f.clean() }
        let source = FerroAppearanceSource(directory: f.home)
        for (key, bad) in [("ada.midnight","../midnight"), ("ada.midnight","Ada.midnight"), ("ada.midnight","foo.a.b"),
                           ("compact","unknown"), ("system","auto"), ("full","all"), ("revision\":7","revision\":-1"),
                           ("schema_version\":1","schema_version\":2"), ("revision\":7","revision\":1,\"private\":2")] {
            try Data(f.config.replacingOccurrences(of: key, with: bad).utf8).write(to: f.preference)
            XCTAssertEqual(source.read(system: f.system).preferences, .fallback, bad)
        }
        try Data(f.config.utf8).write(to: f.preference)
        for (key, bad) in [
            ("midnight","other"), ("theme-schema@1","theme-schema@2"), ("Midnight","<script>"),
            ("1.0.0","1.00.0"), ("\"name\":","\"secret\":1,\"name\":"), ("\"name\":","\"name\":\"x\",\"name\":"),
            ("paper","obsidian"), ("light","dark"), ("font_display","script"), ("A-Z Sans_2","url(https://host)"),
            ("#1d4ed8","red"), ("#1d4ed8","{focus_ring}"), ("{accent}","{radius_sm}"), ("{accent}","{missing}"),
            ("radius_sm\":6","radius_sm\":true"), ("radius_sm\":6","radius_sm\":6.0"),
            ("radius_sm\":6","radius_sm\":\"{space_xl}\""), ("128","129"), ("5000","5001"), ("24","25"),
            ("chart_series_8","chart_series_9"), ("terminal_ansi_muted","terminal_ansi_black"), ("tokens\":{}","tokens\":null")
        ] {
            try Data(f.json.replacingOccurrences(of: key, with: bad).utf8).write(to: f.package)
            let input = source.read(system: f.system)
            XCTAssertNil(input.package, bad)
            XCTAssertEqual(input.preferences.theme, "ferro", bad)
        }
        var bytes = Data(f.json.utf8)
        bytes.append(Data(repeating: 32, count: 262144 - bytes.count))
        try bytes.write(to: f.package)
        XCTAssertNotNil(source.read(system: f.system).package)
        bytes.append(32)
        try bytes.write(to: f.package)
        XCTAssertNil(source.read(system: f.system).package)
        try FileManager.default.removeItem(at: f.package)
        let other = f.home.appendingPathComponent("other")
        try Data(f.json.utf8).write(to: other)
        try FileManager.default.createSymbolicLink(at: f.package, withDestinationURL: other)
        XCTAssertNil(source.read(system: f.system).package)
    }
}

extension FerroAppearanceTests {
    func testNativeProviderRoundTripsMaximumPackageAsOneMessage() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let provider = root.appendingPathComponent("target/release/hello_shell_swiftui")
        try XCTSkipUnless(FileManager.default.isExecutableFile(atPath: provider.path),
                          "Build hello_shell_swiftui to run the live provider check")
        let f = try AppearanceFixture()
        defer { f.clean() }
        let raw = f.json + String(repeating: " ", count: 262_144 - f.json.utf8.count)
        try Data(raw.utf8).write(to: f.package, options: .atomic)
        let source = FerroAppearanceSource(directory: f.home)
        let command = try source.read(system: f.system).bridgeCommand()
        let input = f.home.appendingPathComponent("input.ndjson")
        let output = f.home.appendingPathComponent("output.ndjson")
        var stream = try JSONEncoder().encode(command)
        stream.append(Data("\n{\"op\":\"close\"}\n".utf8))
        try stream.write(to: input)
        try Data().write(to: output)
        let reader = try FileHandle(forReadingFrom: input)
        let writer = try FileHandle(forWritingTo: output)
        defer { try? reader.close(); try? writer.close() }
        let process = Process()
        process.executableURL = provider
        process.standardInput = reader
        process.standardOutput = writer
        try process.run()
        process.waitUntilExit()
        XCTAssertEqual(process.terminationStatus, 0)
        struct Reply: Decodable {
            let kind: String
            let sync_kind: String?
            let payload: String?
        }
        let replies = try Data(contentsOf: output).split(separator: 10).map {
            try JSONDecoder().decode(Reply.self, from: Data($0))
        }
        let messages = replies.filter { $0.kind == "sys_sync" && $0.sync_kind == "sys_sync.appearance" }
        XCTAssertEqual(messages.count, 1)
        let payload = try XCTUnwrap(messages.first?.payload)
        let decoded = try JSONDecoder().decode(BridgePayload.self, from: Data(payload.utf8))
        XCTAssertTrue(decoded.package.json.utf8.elementsEqual(raw.utf8))
    }
}

extension FerroAppearanceTests {
    func testRejectsFailedContrastInAnInactiveVariant() throws {
        let f = try AppearanceFixture()
        defer { f.clean() }
        let source = FerroAppearanceSource(directory: f.home)
        let poisoned = f.json.replacingOccurrences(of: #""tokens":{}"#, with: ##""tokens":{"text_primary":"#ffffff"}"##)
        try Data(poisoned.utf8).write(to: f.package, options: .atomic)
        XCTAssertNil(source.read(system: f.system).package)
    }
}

extension FerroAppearanceTests {
    @MainActor
    func testReleasedMidnightFollowsSystemAndAccessibilityOverrides() throws {
        let f = try AppearanceFixture()
        defer { f.clean() }
        let fixture = try XCTUnwrap(Bundle.module.url(forResource: "midnight.ferro-theme",
                                                      withExtension: "json", subdirectory: "Fixtures"))
        let raw = try Data(contentsOf: fixture)
        try raw.write(to: f.package, options: .atomic)
        let source = FerroAppearanceSource(directory: f.home)
        let shell = FerroShellModel()
        XCTAssertNotNil(shell.applyAppearance(source.read(system: f.system)))
        XCTAssertEqual(shell.ferroTheme.id, "ada.midnight")
        XCTAssertEqual(shell.ferroTheme.accent, Color(ferroHex: "#1d4ed8"))
        XCTAssertTrue(shell.ferroTheme.isDark)
        XCTAssertTrue(try XCTUnwrap(shell.appearance?.css).contains("--ui-accent: #1d4ed8;"))
        XCTAssertTrue(try XCTUnwrap(shell.appearance?.css).contains("--ui-ctrl-h:"))
        XCTAssertEqual(shell.appearance?.snapshot?.tokens.focus_ring, "#1d4ed8")
        XCTAssertEqual(shell.appearance?.snapshot?.reduced_motion, true)
        XCTAssertEqual(shell.appearance?.snapshot?.content_revision, 1)
        let light = FerroSystemAppearance(dark: false, highContrast: false, reduceMotion: false)
        XCTAssertNotNil(shell.applyAppearance(source.read(system: light)))
        XCTAssertFalse(shell.ferroTheme.isDark)
        XCTAssertEqual(shell.appearance?.snapshot?.reduced_motion, false)
        XCTAssertEqual(shell.appearance?.snapshot?.content_revision, 1)
        let forced = FerroSystemAppearance(dark: false, highContrast: true, reduceMotion: false)
        XCTAssertNotNil(shell.applyAppearance(source.read(system: forced)))
        XCTAssertTrue(shell.ferroTheme.isHighContrast)
        XCTAssertEqual(shell.ferroTheme.id, "ada.midnight")
    }
}

extension FerroAppearanceTests {
    @MainActor
    func testSampleShellSubscribesToSharedColorVariables() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let sample = try String(contentsOf: root.appendingPathComponent("examples/hello_shell/main.ferro"), encoding: .utf8)
        for role in ["bg-canvas", "bg-surface", "text-primary", "accent"] {
            XCTAssertTrue(sample.contains("var(--ui-\(role),"), role)
            XCTAssertTrue(FerroShellModel.defaultPosterHTML.contains("var(--ui-\(role),"), role)
        }
        XCTAssertTrue(sample.contains("small{color:var(--ui-accent-text,var(--ui-accent,#7dd3fc))"))
    }
}

extension FerroAppearanceTests {
    @MainActor
    func testLocalWebViewReceivesEngineStylesWithoutReload() async throws {
        let f = try AppearanceFixture()
        defer { f.clean() }
        let source = FerroAppearanceSource(directory: f.home)
        let web = WKWebView()
        let coordinator = WebViewSurface.Coordinator()
        web.navigationDelegate = coordinator
        coordinator.css = try XCTUnwrap(source.read(system: f.system).css)
        web.loadHTMLString(FerroShellModel.defaultPosterHTML, baseURL: nil)
        let readAccent = "getComputedStyle(document.documentElement).getPropertyValue('--ui-accent').trim()"
        let clock = ContinuousClock()
        let deadline = clock.now.advanced(by: .seconds(8))
        var value: String?
        while clock.now < deadline {
            try await Task.sleep(for: .milliseconds(50))
            if web.isLoading { continue }
            value = try await web.evaluateJavaScript(readAccent) as? String
            if value == "#1d4ed8" { break }
        }
        XCTAssertEqual(value, "#1d4ed8")
        let light = FerroSystemAppearance(dark: false, highContrast: false, reduceMotion: false)
        let next = source.read(system: light)
        coordinator.css = next.css
        coordinator.applyAppearance(to: web)
        let updated = try await web.evaluateJavaScript(
            "getComputedStyle(document.documentElement).getPropertyValue('--ui-bg-canvas').trim()"
        ) as? String
        XCTAssertEqual(updated, try XCTUnwrap(next.snapshot?.tokens.bg_canvas))
        XCTAssertNotEqual(updated, source.read(system: f.system).snapshot?.tokens.bg_canvas)
    }
}

extension FerroAppearanceTests {
    @MainActor
    func testPosterLabelUsesReadableAccentTextInDarkFerro() async throws {
        let f = try AppearanceFixture()
        defer { f.clean() }
        try Data(f.config.replacingOccurrences(of: "ada.midnight", with: "ferro").utf8).write(to: f.preference)
        let input = FerroAppearanceSource(directory: f.home).read(system: f.system)
        XCTAssertEqual(input.snapshot?.tokens.accent, "#dc2626")
        let engineColor = try await posterLabelColor(css: XCTUnwrap(input.css))
        XCTAssertEqual(engineColor, "rgb(255, 151, 139)")
        // An engine without the text role must still color the label.
        let olderEngineColor = try await posterLabelColor(css: ":root { --ui-accent: #1d4ed8; }")
        XCTAssertEqual(olderEngineColor, "rgb(29, 78, 216)")
    }

    @MainActor
    private func posterLabelColor(css: String) async throws -> String? {
        let web = WKWebView()
        let coordinator = WebViewSurface.Coordinator()
        web.navigationDelegate = coordinator
        coordinator.css = css
        web.loadHTMLString(FerroShellModel.defaultPosterHTML, baseURL: nil)
        // The engine style arrives after load, so wait for its accent first.
        let readLabel = """
        (() => {
          const label = document.querySelector('.meta');
          const ready = getComputedStyle(document.documentElement).getPropertyValue('--ui-accent').trim();
          return label && ready ? getComputedStyle(label).color : '';
        })()
        """
        let clock = ContinuousClock()
        let deadline = clock.now.advanced(by: .seconds(8))
        while clock.now < deadline {
            try await Task.sleep(for: .milliseconds(50))
            if web.isLoading { continue }
            if let color = try await web.evaluateJavaScript(readLabel) as? String, !color.isEmpty { return color }
        }
        return nil
    }
}
