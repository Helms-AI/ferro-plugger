import AppKit
import Foundation
import Observation
import SwiftUI
import WebKit

// MARK: - Typed Wire Contracts (NDJSON Bridge & ferro-architect JSON)

struct FerroBridgeEvent: Decodable, Sendable {
    let kind: String
    let title: String?
    let width: Int?
    let height: Int?
    let html: String?
    let script: String?
    let ok: Bool?
    let auditOk: Bool?
    let ir: FerroIrDocumentDTO?
    let tckPassed: Int?
    let tckFailed: Int?

    enum CodingKeys: String, CodingKey {
        case kind, title, width, height, html, script, ok, ir
        case auditOk = "audit_ok"
        case tckPassed = "tck_passed"
        case tckFailed = "tck_failed"
    }
}

struct FerroBridgeCommand: Encodable, Sendable {
    let op: String
    let id: String?
    let actionId: String?
    let value: String?
    let checked: Bool?
    let html: String?
    let script: String?
    let syncKind: String?
    let payload: String?

    enum CodingKeys: String, CodingKey {
        case op, id, value, checked, html, script, payload
        case syncKind = "sync_kind"
        case actionId = "action_id"
    }

    init(
        op: String,
        id: String? = nil,
        actionId: String? = nil,
        value: String? = nil,
        checked: Bool? = nil,
        html: String? = nil,
        script: String? = nil,
        syncKind: String? = nil,
        payload: String? = nil
    ) {
        self.op = op
        self.id = id
        self.actionId = actionId
        self.value = value
        self.checked = checked
        self.html = html
        self.script = script
        self.syncKind = syncKind
        self.payload = payload
    }
}

struct GovernanceViolationDTO: Decodable, Sendable, Identifiable {
    let rule: String
    let file: String
    let line: Int
    let col: Int
    let message: String

    var id: String { "\(rule):\(file):\(line):\(col)" }
}

struct GovernanceReportDTO: Decodable, Sendable {
    let schemaVersion: Int
    let ok: Bool
    let filesScanned: Int
    let durationMs: Int
    let violations: [GovernanceViolationDTO]

    enum CodingKeys: String, CodingKey {
        case ok, violations
        case schemaVersion = "schema_version"
        case filesScanned = "files_scanned"
        case durationMs = "duration_ms"
    }
}

enum BridgeConnectionState: String, Sendable {
    case idle = "Standby"
    case running = "Connected"
    case closed = "Closed"
    case unavailable = "Binary Missing"
}

// MARK: - Observable Shell Controller (@MainActor, Swift 6 Strict Concurrency)

@MainActor
@Observable
final class FerroShellModel {
    let contractID: String = "@ferro/shell@1"
    let targetTriple: String = "macos-arm64"
    let backendID: String = "macos-swiftui"

    var windowTitle: String = "Ferro Plugger Shell"
    var connectionState: BridgeConnectionState = .idle
    var irDocument: FerroIrDocumentDTO?
    var ferroTheme: FerroTheme {
        appearance?.snapshot?.theme ?? irDocument.map { FerroTheme(from: $0.theme) } ?? .defaultFerro
    }
    private(set) var appearance: FerroAppearanceInput?
    private let appearanceSource: FerroAppearanceSource?
    private let writer = DispatchQueue(label: "ferro.shell.commands")
    var htmlDocument: String = FerroShellModel.defaultPosterHTML
    var htmlRevision: Int = 0
    var pendingScript: String?
    var jsRevision: Int = 0

    var tckSummary: String = "Not run"
    var tckHealthy: Bool?
    var governanceSummary: String = "Not checked"
    var governanceHealthy: Bool?
    var governanceViolations: [GovernanceViolationDTO] = []
    var statusNotice: String?

    private var shellProcess: Process?
    private var stdinPipe: Pipe?
    private var readerTask: Task<Void, Never>?

    private let repoRoot: URL
    private let shellBinaryURL: URL
    private let architectBinaryURL: URL

    init() {
        let env = ProcessInfo.processInfo.environment
        let root = FerroShellModel.resolveRepoRoot(env: env)
        appearanceSource = FerroAppearanceSource.configured(
            environment: env, home: FileManager.default.homeDirectoryForCurrentUser
        )
        self.repoRoot = root
        self.shellBinaryURL = env["FERRO_PLUGGER_SHELL_BIN"].map(URL.init(fileURLWithPath:))
            ?? root.appendingPathComponent("target/release/hello_shell_swiftui")
        self.architectBinaryURL = env["FERRO_ARCHITECT_BIN"].map(URL.init(fileURLWithPath:))
            ?? root.appendingPathComponent("target/release/ferro-architect")
    }

    func applyAppearance(_ input: FerroAppearanceInput) -> FerroBridgeCommand? {
        guard input != appearance else { return nil }
        appearance = input
        return try? input.bridgeCommand()
    }

    func followAppearance() async {
        guard let source = appearanceSource else { return }
        while !Task.isCancelled {
            let system = FerroSystemAppearance.current
            let input = await Task.detached(priority: .utility) { source.read(system: system) }.value
            guard !Task.isCancelled else { return }
            if let command = applyAppearance(input) { sendCommand(command) }
            do { try await Task.sleep(for: .seconds(1)) } catch { return }
        }
    }

    func startBridgeIfAvailable() {
        guard shellProcess == nil else { return }
        guard FileManager.default.isExecutableFile(atPath: shellBinaryURL.path) else {
            connectionState = .unavailable
            statusNotice = "Build the Ferro bridge binary with: ferro build --plugger examples/hello_shell/plugger.swiftui.lock examples/hello_shell/main.ferro -o target/release/hello_shell_swiftui"
            return
        }

        let proc = Process()
        let inPipe = Pipe()
        let outPipe = Pipe()
        proc.executableURL = shellBinaryURL
        proc.currentDirectoryURL = repoRoot
        proc.standardInput = inPipe
        proc.standardOutput = outPipe
        proc.standardError = FileHandle.nullDevice

        do {
            try proc.run()
        } catch {
            connectionState = .unavailable
            statusNotice = "Unable to launch Ferro bridge: \(error.localizedDescription)"
            return
        }

        shellProcess = proc
        stdinPipe = inPipe
        if let command = try? appearance?.bridgeCommand() { sendCommand(command) }
        connectionState = .running
        statusNotice = nil

        let readHandle = outPipe.fileHandleForReading
        readerTask = Task { [weak self] in
            do {
                for try await line in readHandle.bytes.lines {
                    guard let self else { break }
                    self.consumeBridgeLine(line)
                }
            } catch {
                // Stream ended on process shutdown.
            }
            guard let self else { return }
            if self.connectionState == .running {
                self.connectionState = .closed
            }
        }
    }

    func stopBridge() {
        sendCommand(FerroBridgeCommand(op: "close"))
        if let handle = stdinPipe?.fileHandleForWriting {
            writer.async { try? handle.close() }
        }
        readerTask?.cancel()
        readerTask = nil
        if let proc = shellProcess, proc.isRunning {
            proc.terminate()
        }
        shellProcess = nil
        stdinPipe = nil
        connectionState = .closed
    }

    func runTCK() {
        if shellProcess == nil {
            startBridgeIfAvailable()
        }
        guard connectionState == .running else { return }
        sendCommand(FerroBridgeCommand(op: "tck"))
    }

    func reloadSurface() {
        if shellProcess == nil {
            startBridgeIfAvailable()
        }
        guard connectionState == .running else { return }
        sendCommand(FerroBridgeCommand(op: "reload"))
    }

    func dispatchIrAction(_ action: FerroIrAction) {
        guard connectionState == .running else { return }
        switch action {
        case .button(let id, let actionId):
            sendCommand(FerroBridgeCommand(op: "action", id: actionId, actionId: id))
        case .toggle(let id, let actionId, let checked):
            sendCommand(FerroBridgeCommand(op: "toggle", id: id, actionId: actionId, checked: checked))
        case .inputChange(let id, let actionId, let value):
            sendCommand(FerroBridgeCommand(op: "input", id: id, actionId: actionId, value: value))
        case .selectOption(let id, let actionId, let value):
            sendCommand(FerroBridgeCommand(op: "select", id: id, actionId: actionId, value: value))
        case .selectNav(let id):
            sendCommand(FerroBridgeCommand(op: "nav", id: id))
        }
    }

    func checkGovernance() {
        let binPath = architectBinaryURL.path
        let rootPath = repoRoot.path
        guard FileManager.default.isExecutableFile(atPath: binPath) else {
            governanceHealthy = false
            governanceSummary = "ferro-architect missing"
            statusNotice = "Build target/release/ferro-architect to run governance checks."
            return
        }

        Task { [weak self] in
            let output = await FerroShellModel.runGovernanceSubprocess(
                executablePath: binPath,
                rootPath: rootPath
            )
            guard let self else { return }
            switch output {
            case .success(let report):
                self.governanceHealthy = report.ok
                self.governanceViolations = report.violations
                let countLabel = report.violations.count == 1 ? "1 violation" : "\(report.violations.count) violations"
                self.governanceSummary = "\(countLabel) · \(report.durationMs) ms"
                self.statusNotice = nil
            case .failure(let err):
                self.governanceHealthy = false
                self.governanceSummary = "Error"
                self.statusNotice = err.localizedDescription
            }
        }
    }

    private func sendCommand(_ command: FerroBridgeCommand) {
        guard let handle = stdinPipe?.fileHandleForWriting,
              let data = try? JSONEncoder().encode(command) else { return }
        // A full package can exceed the pipe buffer. Serialize all commands
        // off the UI thread so the main actor can keep draining responses.
        writer.async {
            var payload = data
            payload.append(0x0A)
            try? handle.write(contentsOf: payload)
        }
    }

    private func consumeBridgeLine(_ line: String) {
        guard let data = line.data(using: .utf8),
              let event = try? JSONDecoder().decode(FerroBridgeEvent.self, from: data) else {
            return
        }
        switch event.kind {
        case "render_ir":
            if let doc = event.ir {
                irDocument = doc
                if !doc.title.isEmpty {
                    windowTitle = doc.title
                }
                connectionState = .running
            }
        case "open":
            if let title = event.title, !title.isEmpty {
                windowTitle = title
            }
            if let html = event.html, !html.isEmpty {
                htmlDocument = html
                htmlRevision += 1
            }
            connectionState = .running
        case "navigate":
            if let html = event.html {
                htmlDocument = html
                htmlRevision += 1
            }
        case "eval_js":
            if let script = event.script {
                pendingScript = script
                jsRevision += 1
            }
        case "tck":
            let passed = event.tckPassed ?? 0
            let failed = event.tckFailed ?? 0
            tckHealthy = (event.ok ?? false) && failed == 0
            tckSummary = "\(passed) / \(passed + failed) passed"
        case "closed":
            connectionState = .closed
        default:
            break
        }
    }

    private static func runGovernanceSubprocess(
        executablePath: String,
        rootPath: String
    ) async -> Result<GovernanceReportDTO, NSError> {
        await Task.detached(priority: .userInitiated) {
            let proc = Process()
            let outPipe = Pipe()
            proc.executableURL = URL(fileURLWithPath: executablePath)
            proc.arguments = ["governance", "--root", rootPath, "--json"]
            proc.standardOutput = outPipe
            proc.standardError = FileHandle.nullDevice
            do {
                try proc.run()
                let data = outPipe.fileHandleForReading.readDataToEndOfFile()
                proc.waitUntilExit()
                let decoded = try JSONDecoder().decode(GovernanceReportDTO.self, from: data)
                return .success(decoded)
            } catch {
                return .failure(error as NSError)
            }
        }.value
    }

    private static func resolveRepoRoot(env: [String: String]) -> URL {
        if let explicit = env["FERRO_PLUGGER_ROOT"], !explicit.isEmpty {
            return URL(fileURLWithPath: explicit)
        }
        let fm = FileManager.default
        var candidate = URL(fileURLWithPath: fm.currentDirectoryPath)
        for _ in 0..<6 {
            let lockProbe = candidate.appendingPathComponent("examples/hello_shell/plugger.swiftui.lock").path
            if fm.fileExists(atPath: lockProbe) {
                return candidate
            }
            let parent = candidate.deletingLastPathComponent()
            if parent.path == candidate.path { break }
            candidate = parent
        }
        let sourceURL = URL(fileURLWithPath: #filePath)
        return sourceURL
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
    }

    static let defaultPosterHTML: String = """
    <!doctype html>
    <html>
    <head>
    <meta charset="utf-8">
    <style>
      :root { color-scheme: dark light; background: Canvas; }
      body {
        margin: 0; height: 100vh; display: grid; place-items: center;
        font: 14px/1.5 -apple-system, BlinkMacSystemFont, sans-serif;
        background: var(--ui-bg-canvas, Canvas); color: var(--ui-text-primary, CanvasText);
      }
      .poster {
        max-width: 460px; padding: 28px 32px; border-radius: 10px;
        background: var(--ui-bg-surface, Field); border: 1px solid var(--ui-border-subtle, ButtonBorder);
      }
      .meta { color: var(--ui-accent-text, var(--ui-accent, LinkText)); font: 12px ui-monospace, SFMono-Regular, monospace; }
      h1 { margin: 8px 0 10px; font-size: 19px; font-weight: 600; }
      p { margin: 0; color: var(--ui-text-secondary, FieldText); }
    </style>
    </head>
    <body>
      <main class="poster">
        <div class="meta">Ferro Plugger · @ferro/shell@1 · macos-swiftui</div>
        <h1>Pure-Ferro Shell Host Ready</h1>
        <p>Waiting for compiled Ferro NDJSON bridge stream. Build target/release/hello_shell_swiftui and select Reload to stream live shell content.</p>
      </main>
    </body>
    </html>
    """
}

// MARK: - NSViewRepresentable WKWebView Surface

struct WebViewSurface: NSViewRepresentable {
    @Environment(\.ferroAppearance) private var appearance
    let html: String
    let htmlRevision: Int
    let script: String?
    let jsRevision: Int

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        context.coordinator.css = appearance?.css
        context.coordinator.lastHTMLRevision = htmlRevision
        webView.loadHTMLString(html, baseURL: nil)
        return webView
    }

    func updateNSView(_ webView: WKWebView, context: Context) {
        if context.coordinator.css != appearance?.css {
            context.coordinator.css = appearance?.css
            if !webView.isLoading { context.coordinator.applyAppearance(to: webView) }
        }
        if context.coordinator.lastHTMLRevision != htmlRevision {
            context.coordinator.lastHTMLRevision = htmlRevision
            webView.loadHTMLString(html, baseURL: nil)
        }
        if context.coordinator.lastJSRevision != jsRevision, let script {
            context.coordinator.lastJSRevision = jsRevision
            webView.evaluateJavaScript(script, completionHandler: nil)
        }
    }

    @MainActor
    final class Coordinator: NSObject, WKNavigationDelegate {
        var lastHTMLRevision: Int = -1
        var lastJSRevision: Int = 0
        var css: String?

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            if css != nil { applyAppearance(to: webView) }
        }

        func applyAppearance(to webView: WKWebView) {
            // Only style local loadHTMLString documents. Pass engine output
            // as an isolated argument so no package text becomes JavaScript.
            webView.callAsyncJavaScript("""
                if (document.URL !== "about:blank") return;
                const style = document.querySelector("style[data-ferro-appearance]") || document.createElement("style");
                if (!css) { style.remove(); return; }
                style.dataset.ferroAppearance = "";
                style.textContent = css;
                document.head.appendChild(style);
                """, arguments: ["css": css ?? ""], in: nil, in: .defaultClient, completionHandler: nil)
        }
    }
}

// MARK: - Native macOS NavigationSplitView Shell

struct FerroPluggerContentView: View {
    @Bindable var model: FerroShellModel

    var body: some View {
        NavigationSplitView {
            List {
                Section("Runtime") {
                    LabeledContent("Contract") {
                        Text(model.contractID)
                            .font(.system(.callout, design: .monospaced))
                            .textSelection(.enabled)
                    }
                    LabeledContent("Target") {
                        Text(model.targetTriple)
                            .font(.system(.callout, design: .monospaced))
                    }
                    LabeledContent("Backend") {
                        Text(model.backendID)
                            .font(.system(.callout, design: .monospaced))
                    }
                    LabeledContent("Bridge") {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(bridgeStatusColor)
                                .frame(width: 8, height: 8)
                            Text(model.connectionState.rawValue)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section("Verification") {
                    LabeledContent("TCK") {
                        Text(model.tckSummary)
                            .foregroundStyle(statusColor(model.tckHealthy))
                    }
                    LabeledContent("Governance") {
                        Text(model.governanceSummary)
                            .foregroundStyle(statusColor(model.governanceHealthy))
                    }
                    if !model.governanceViolations.isEmpty {
                        ForEach(model.governanceViolations) { violation in
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(violation.rule) · \(violation.file):\(violation.line)")
                                    .font(.system(.caption, design: .monospaced))
                                Text(violation.message)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .listStyle(.sidebar)
            .navigationSplitViewColumnWidth(min: 230, ideal: 260, max: 310)
        } detail: {
            VStack(spacing: 0) {
                if let irDocument = model.irDocument {
                    FerroIrDocumentView(document: irDocument) { action in
                        model.dispatchIrAction(action)
                    }
                    .frame(minWidth: 480, maxWidth: .infinity, minHeight: 360, maxHeight: .infinity)
                } else {
                    WebViewSurface(
                        html: model.htmlDocument,
                        htmlRevision: model.htmlRevision,
                        script: model.pendingScript,
                        jsRevision: model.jsRevision
                    )
                    .frame(minWidth: 480, maxWidth: .infinity, minHeight: 360, maxHeight: .infinity)
                }

                if let notice = model.statusNotice {
                    Divider()
                    HStack(spacing: 8) {
                        Image(systemName: "info.circle")
                            .foregroundStyle(.secondary)
                        Text(notice)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                        Spacer()
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.bar)
                }
            }
        }
        .navigationTitle(model.windowTitle)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button("Reload") {
                    model.reloadSurface()
                }
                Button("Check Governance") {
                    model.checkGovernance()
                }
                Button("Run TCK") {
                    model.runTCK()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .environment(\.ferroAppearance, model.appearance)
        .environment(\.ferroTheme, model.ferroTheme)
        .tint(model.appearance?.snapshot?.theme.accent)
        .preferredColorScheme(shellScheme)
        .transaction { transaction in
            if model.appearance?.snapshot?.reduced_motion == true {
                transaction.disablesAnimations = true
            }
        }
        .task {
            model.startBridgeIfAvailable()
            await model.followAppearance()
        }
        .onDisappear {
            model.stopBridge()
        }
    }

    private var shellScheme: ColorScheme? {
        guard model.appearance?.snapshot != nil || model.irDocument != nil else { return nil }
        return model.ferroTheme.isDark ? .dark : .light
    }

    private var bridgeStatusColor: Color {
        switch model.connectionState {
        case .running: return .green
        case .idle: return .secondary
        case .closed: return .orange
        case .unavailable: return .red
        }
    }

    private func statusColor(_ ok: Bool?) -> Color {
        guard let ok else { return .secondary }
        return ok ? .green : .red
    }
}

@MainActor
final class FerroPluggerAppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)
        DispatchQueue.main.async {
            for window in NSApplication.shared.windows {
                window.makeKeyAndOrderFront(nil)
                window.orderFrontRegardless()
            }
            NSApplication.shared.activate(ignoringOtherApps: true)
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}

@main
struct FerroPluggerSwiftUIApp: App {
    @NSApplicationDelegateAdaptor(FerroPluggerAppDelegate.self) private var appDelegate
    @State private var model = FerroShellModel()

    var body: some Scene {
        WindowGroup {
            FerroPluggerContentView(model: model)
                .frame(minWidth: 740, minHeight: 480)
        }
    }
}
