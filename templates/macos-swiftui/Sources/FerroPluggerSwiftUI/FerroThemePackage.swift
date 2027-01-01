import Foundation

// JSONDecoder discards duplicate and unknown keys, accepts trailing commas,
// and coerces 1.0 to Int. Compare the original structure with the exact
// required field count. Both formats have only string and unsigned integer leaves.
enum AppearanceJSON {
    static func matches(_ data: Data, fields: Int) -> Bool {
        var quoted = false
        var escaped = false
        var comma = false
        var count = 0
        for byte in data {
            if quoted {
                if escaped { escaped = false }
                else if byte == 92 { escaped = true }
                else if byte == 34 { quoted = false }
                continue
            }
            switch byte {
            case 9, 10, 13, 32: continue
            case 34: quoted = true
            case 58: count += 1
            case 93, 125: if comma { return false }
            case 44, 48...57, 91, 123: break
            default: return false
            }
            comma = byte == 44
        }
        return count == fields
    }
}

enum FerroBase: String, Decodable {
    case ferro, obsidian, cobalt, paper
    case ferroLight = "ferro-light"
    case cobaltLight = "cobalt-light"
    case highContrast = "high-contrast"

    var mode: FerroPreferences.Mode {
        switch self {
        case .ferro, .obsidian, .cobalt: .dark
        case .paper, .ferroLight, .cobaltLight: .light
        case .highContrast: .highContrast
        }
    }
}

/// Validate only the transfer format. The consumer's engine selects the
/// variant, resolves references, checks contrast and renders the result.
struct FerroInstalledTheme: Encodable, Equatable, Sendable {
    let author: String
    let slug: String
    let json: String

    init?(author: String, slug: String, data: Data) {
        guard data.count <= 262_144,
              author.wholeMatch(of: /[a-z0-9-]+/) != nil,
              slug.wholeMatch(of: /[a-z0-9-]{1,64}/) != nil,
              let raw = String(data: data, encoding: .utf8),
              let package = try? JSONDecoder().decode(Package.self, from: data),
              package.schema_version == 1, package.contract_id == "@ferro/theme-schema@1",
              package.id == slug, (1...80).contains(package.name.unicodeScalars.count),
              !package.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              package.name.rangeOfCharacter(from: .controlCharacters.union(.init(charactersIn: "<>"))) == nil,
              package.version.wholeMatch(of: /(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)/) != nil,
              (1...3).contains(package.variants.count),
              Set(package.variants.map(\.mode)).count == package.variants.count,
              package.variants.allSatisfy(\.valid),
              AppearanceJSON.matches(data, fields: package.variants.reduce(6) { $0 + 3 + $1.tokens.count })
        else { return nil }
        self.author = author
        self.slug = slug
        self.json = raw
    }

    private struct Package: Decodable {
        let schema_version: UInt
        let contract_id, id, name, version: String
        let variants: [Variant]
    }

    private struct Variant: Decodable {
        let mode: FerroPreferences.Mode
        let base: FerroBase
        let tokens: [String: OverrideValue]

        var valid: Bool {
            guard mode == base.mode, tokens.count <= 80 else { return false }
            for (key, value) in tokens {
                guard let kind = Kind(key) else { return false }
                var visited: Set<String> = [key]
                var current = value
                while case .reference(let target) = current {
                    guard visited.insert(target).inserted, let next = tokens[target] else { return false }
                    current = next
                }
                guard kind.accepts(current) else { return false }
            }
            return true
        }
    }

    private enum OverrideValue: Decodable {
        case number(UInt), text(String), reference(String)

        init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            if let number = try? container.decode(UInt.self) {
                self = .number(number)
            } else {
                let text = try container.decode(String.self)
                if text.hasPrefix("{"), text.hasSuffix("}") {
                    self = .reference(String(text.dropFirst().dropLast()))
                } else {
                    self = .text(text)
                }
            }
        }
    }

    private enum Kind {
        case color, font, integer(UInt)

        private static let colors: Set<String> = [
            "bg_canvas", "bg_rail", "bg_surface", "bg_elevated", "border_row", "border_subtle",
            "border_strong", "text_primary", "text_secondary", "text_muted", "accent", "accent_fg",
            "accent_soft", "success", "success_soft", "danger", "danger_soft", "info", "info_soft",
            "warning", "warning_soft", "reason", "reason_soft", "signal", "signal_node", "signal_soft",
            "focus_ring", "chart_grid", "chart_axis", "chart_tick", "chart_tooltip_bg", "chart_tooltip_fg",
            "chart_tooltip_border", "terminal_bg", "terminal_fg", "terminal_cursor", "terminal_selection_bg",
            "terminal_ansi_red", "terminal_ansi_green", "terminal_ansi_yellow", "terminal_ansi_blue",
            "terminal_ansi_magenta", "terminal_ansi_cyan", "terminal_ansi_muted"
        ]

        init?(_ key: String) {
            switch key {
            case "font_sans", "font_display", "font_mono": self = .font
            case "radius_sm", "atom_button_radius_px", "atom_input_radius_px", "atom_badge_radius_px":
                self = .integer(24)
            case "space_xs", "space_sm", "space_md", "space_lg", "space_xl": self = .integer(128)
            case "dur_fast_ms", "dur_med_ms", "dur_slow_ms": self = .integer(5000)
            default:
                guard Self.colors.contains(key) || key.wholeMatch(of: /chart_series_[1-8]/) != nil else { return nil }
                self = .color
            }
        }

        func accepts(_ value: OverrideValue) -> Bool {
            switch (self, value) {
            case (.color, .text(let s)): s.wholeMatch(of: /#[a-fA-F0-9]{6}/) != nil
            case (.font, .text(let s)): s.wholeMatch(of: /[A-Za-z0-9 _-]{1,64}/) != nil
            case (.integer(let limit), .number(let n)): n <= limit
            default: false
            }
        }
    }
}
