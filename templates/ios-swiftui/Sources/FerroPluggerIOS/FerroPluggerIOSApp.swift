import Foundation
import Observation
import SwiftUI
import WebKit

// Strictly typed stdio_ndjson wire contracts matching src/plugger/layers/stdio_ndjson.ferro.
public struct FerroIOSBridgeEvent: Decodable, Sendable {
    public let kind: String
    public let title: String?
    public let html: String?
    public let script: String?
    public let ok: Bool?
    public let tckPassed: Int?
    public let tckFailed: Int?

    enum CodingKeys: String, CodingKey {
        case kind, title, html, script, ok
        case tckPassed = "tck_passed"
        case tckFailed = "tck_failed"
    }
}

public struct FerroIOSBridgeCommand: Encodable, Sendable {
    public let op: String
    public let html: String?
    public let script: String?

    public init(op: String, html: String? = nil, script: String? = nil) {
        self.op = op
        self.html = html
        self.script = script
    }
}

public protocol FerroIOSBridgeTransport: Sendable {
    func send(_ encodedLine: String) async
}

@MainActor
@Observable
public final class FerroIOSShellModel {
    public let contractID: String = "@ferro/shell@1"
    public let targetTriple: String = "ios-arm64"
    public let backendID: String = "ios-swiftui"

    public var title: String = "Ferro Plugger iOS"
    public var htmlDocument: String = FerroIOSShellModel.defaultPosterHTML
    public var htmlRevision: Int = 0
    public var pendingScript: String?
    public var jsRevision: Int = 0
    public var tckSummary: String = "Not run"

    private let transport: (any FerroIOSBridgeTransport)?

    public init(transport: (any FerroIOSBridgeTransport)? = nil) {
        self.transport = transport
    }

    public func ingestNDJSONLine(_ line: String) {
        guard let data = line.data(using: .utf8),
              let ev = try? JSONDecoder().decode(FerroIOSBridgeEvent.self, from: data) else {
            return
        }
        switch ev.kind {
        case "open":
            if let t = ev.title, !t.isEmpty { title = t }
            if let h = ev.html, !h.isEmpty { htmlDocument = h; htmlRevision += 1 }
        case "navigate":
            if let h = ev.html { htmlDocument = h; htmlRevision += 1 }
        case "eval_js":
            if let s = ev.script { pendingScript = s; jsRevision += 1 }
        case "tck":
            let p = ev.tckPassed ?? 0
            let f = ev.tckFailed ?? 0
            tckSummary = "\(p) / \(p + f) passed"
        default:
            break
        }
    }

    public func dispatch(_ cmd: FerroIOSBridgeCommand) {
        guard let transport,
              let data = try? JSONEncoder().encode(cmd),
              let line = String(data: data, encoding: .utf8) else { return }
        Task { await transport.send(line + "\n") }
    }

    public static let defaultPosterHTML: String = """
    <!doctype html><html><meta name="viewport" content="width=device-width,initial-scale=1">
    <body style="margin:0;height:100vh;display:grid;place-items:center;background:#0f141e;color:#e6edf3;font:15px -apple-system,sans-serif">
      <main style="padding:24px;border-radius:12px;background:#161d2b;border:1px solid #263248;max-width:340px">
        <div style="color:#7dd3fc;font:12px ui-monospace,monospace">Ferro Plugger · @ferro/shell@1 · ios-swiftui</div>
        <h1 style="font-size:18px;margin:8px 0">iOS SwiftUI Shell Ready</h1>
        <p style="color:#9fb0c8;margin:0">Connect an embedded Ferro static archive or NDJSON bridge transport to stream live shell frames.</p>
      </main>
    </body></html>
    """
}

#if canImport(UIKit)
import UIKit

public struct IOSWebViewSurface: UIViewRepresentable {
    public let html: String
    public let htmlRevision: Int
    public let script: String?
    public let jsRevision: Int

    public func makeCoordinator() -> Coordinator { Coordinator() }

    public func makeUIView(context: Context) -> WKWebView {
        let view = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())
        context.coordinator.lastHTMLRevision = htmlRevision
        view.loadHTMLString(html, baseURL: nil)
        return view
    }

    public func updateUIView(_ view: WKWebView, context: Context) {
        if context.coordinator.lastHTMLRevision != htmlRevision {
            context.coordinator.lastHTMLRevision = htmlRevision
            view.loadHTMLString(html, baseURL: nil)
        }
        if context.coordinator.lastJSRevision != jsRevision, let script {
            context.coordinator.lastJSRevision = jsRevision
            view.evaluateJavaScript(script, completionHandler: nil)
        }
    }

    public final class Coordinator {
        var lastHTMLRevision: Int = -1
        var lastJSRevision: Int = 0
    }
}

public struct FerroPluggerIOSRootView: View {
    @Bindable var model: FerroIOSShellModel

    public init(model: FerroIOSShellModel) {
        self.model = model
    }

    public var body: some View {
        NavigationStack {
            IOSWebViewSurface(
                html: model.htmlDocument,
                htmlRevision: model.htmlRevision,
                script: model.pendingScript,
                jsRevision: model.jsRevision
            )
            .navigationTitle(model.title)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Run TCK") {
                        model.dispatch(FerroIOSBridgeCommand(op: "tck"))
                    }
                }
            }
        }
    }
}
#endif
