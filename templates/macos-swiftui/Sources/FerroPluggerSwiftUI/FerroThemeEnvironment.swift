import AppKit
import SwiftUI

// MARK: - @ferro/theme@1 Wire Contract

/// Typed wire DTO matching `ferro-ui`'s `swiftui-ir` JSON schema v1 `theme` object.
public struct FerroThemeTokensDTO: Decodable, Sendable, Equatable {
    public let id: String
    public let name: String
    public let isDark: Bool
    public let bgCanvas: String
    public let bgSurface: String
    public let bgElevated: String
    public let borderSubtle: String
    public let borderStrong: String
    public let textPrimary: String
    public let textSecondary: String
    public let textMuted: String
    public let accent: String
    public let accentFg: String
    public let success: String
    public let warning: String
    public let danger: String
    public let fontDisplay: String
    public let fontSans: String
    public let fontMono: String
    public let radiusSm: CGFloat?
    public let radiusMd: CGFloat?
    public let radiusLg: CGFloat?

    enum CodingKeys: String, CodingKey {
        case id, name, accent, success, warning, danger
        case isDark = "is_dark"
        case bgCanvas = "bg_canvas"
        case bgSurface = "bg_surface"
        case bgElevated = "bg_elevated"
        case borderSubtle = "border_subtle"
        case borderStrong = "border_strong"
        case textPrimary = "text_primary"
        case textSecondary = "text_secondary"
        case textMuted = "text_muted"
        case accentFg = "accent_fg"
        case fontDisplay = "font_display"
        case fontSans = "font_sans"
        case fontMono = "font_mono"
        case radiusSm = "radius_sm"
        case radiusMd = "radius_md"
        case radiusLg = "radius_lg"
    }

    public init(
        id: String,
        name: String,
        isDark: Bool,
        bgCanvas: String,
        bgSurface: String,
        bgElevated: String,
        borderSubtle: String,
        borderStrong: String,
        textPrimary: String,
        textSecondary: String,
        textMuted: String,
        accent: String,
        accentFg: String,
        success: String,
        warning: String,
        danger: String,
        fontDisplay: String = "Syne",
        fontSans: String = "SF Pro",
        fontMono: String = "IBM Plex Mono",
        radiusSm: CGFloat? = nil,
        radiusMd: CGFloat? = nil,
        radiusLg: CGFloat? = nil
    ) {
        self.id = id
        self.name = name
        self.isDark = isDark
        self.bgCanvas = bgCanvas
        self.bgSurface = bgSurface
        self.bgElevated = bgElevated
        self.borderSubtle = borderSubtle
        self.borderStrong = borderStrong
        self.textPrimary = textPrimary
        self.textSecondary = textSecondary
        self.textMuted = textMuted
        self.accent = accent
        self.accentFg = accentFg
        self.success = success
        self.warning = warning
        self.danger = danger
        self.fontDisplay = fontDisplay
        self.fontSans = fontSans
        self.fontMono = fontMono
        self.radiusSm = radiusSm
        self.radiusMd = radiusMd
        self.radiusLg = radiusLg
    }

    // MARK: - 6 Official @ferro/theme@1 Presets

    public static let ferro = FerroThemeTokensDTO(
        id: "ferro", name: "Ferro", isDark: true,
        bgCanvas: "#0b0d12", bgSurface: "#131720", bgElevated: "#1c212e",
        borderSubtle: "#272e3f", borderStrong: "#3e4860",
        textPrimary: "#f1f5f9", textSecondary: "#a1adbf", textMuted: "#7c879b",
        accent: "#dc2626", accentFg: "#ffffff",
        success: "#34d399", warning: "#fbbf24", danger: "#f87171"
    )

    public static let ferroLight = FerroThemeTokensDTO(
        id: "ferro-light", name: "Ferro Light", isDark: false,
        bgCanvas: "#f8fafc", bgSurface: "#ffffff", bgElevated: "#f1f5f9",
        borderSubtle: "#e2e8f0", borderStrong: "#94a3b8",
        textPrimary: "#0f172a", textSecondary: "#475569", textMuted: "#64748b",
        accent: "#b91c1c", accentFg: "#ffffff",
        success: "#15803d", warning: "#b45309", danger: "#b91c1c"
    )

    public static let obsidian = FerroThemeTokensDTO(
        id: "obsidian", name: "Obsidian", isDark: true,
        bgCanvas: "#0b0f17", bgSurface: "#121826", bgElevated: "#1b2436",
        borderSubtle: "#243047", borderStrong: "#3b4c6e",
        textPrimary: "#e6edf3", textSecondary: "#9fb0c8", textMuted: "#7c8ea8",
        accent: "#38bdf8", accentFg: "#08121f",
        success: "#34d399", warning: "#fbbf24", danger: "#f87171"
    )

    public static let paper = FerroThemeTokensDTO(
        id: "paper", name: "Paper", isDark: false,
        bgCanvas: "#f8fafc", bgSurface: "#ffffff", bgElevated: "#f1f5f9",
        borderSubtle: "#e2e8f0", borderStrong: "#94a3b8",
        textPrimary: "#0f172a", textSecondary: "#475569", textMuted: "#64748b",
        accent: "#1d4ed8", accentFg: "#ffffff",
        success: "#15803d", warning: "#b45309", danger: "#b91c1c"
    )

    public static let helms = FerroThemeTokensDTO(
        id: "helms", name: "Helms", isDark: true,
        bgCanvas: "#090d16", bgSurface: "#111827", bgElevated: "#1c2538",
        borderSubtle: "#263248", borderStrong: "#3f5273",
        textPrimary: "#f1f5f9", textSecondary: "#a5b4cf", textMuted: "#7b8ba6",
        accent: "#60a5fa", accentFg: "#07101f",
        success: "#22c55e", warning: "#f59e0b", danger: "#ef4444"
    )

    public static let highContrast = FerroThemeTokensDTO(
        id: "high-contrast", name: "High Contrast", isDark: true,
        bgCanvas: "#000000", bgSurface: "#0a0a0a", bgElevated: "#161616",
        borderSubtle: "#767676", borderStrong: "#ffffff",
        textPrimary: "#ffffff", textSecondary: "#e5e5e5", textMuted: "#cccccc",
        accent: "#ffd400", accentFg: "#000000",
        success: "#4ade80", warning: "#fde047", danger: "#ff6b6b",
        radiusSm: 2, radiusMd: 4, radiusLg: 6
    )

    /// All 6 official `@ferro/theme@1` presets.
    public static let allPresets: [FerroThemeTokensDTO] = [
        .ferro, .ferroLight, .obsidian, .paper, .helms, .highContrast,
    ]

    /// Strategy lookup matching `ferro-ui`'s `resolve_theme_by_id`.
    public static func preset(for id: String) -> FerroThemeTokensDTO {
        switch id {
        case "ferro-light": return .ferroLight
        case "obsidian": return .obsidian
        case "paper": return .paper
        case "helms": return .helms
        case "high-contrast": return .highContrast
        default: return .ferro
        }
    }

    // MARK: - WCAG 2.1 Relative Luminance & Contrast Ratio

    /// Computes exact WCAG 2.1 relative luminance for a `#RRGGBB` hex string.
    public static func wcagRelativeLuminance(hex: String) -> Double {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var raw: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&raw)
        let r = linearize(Double((raw >> 16) & 0xFF) / 255.0)
        let g = linearize(Double((raw >> 8) & 0xFF) / 255.0)
        let b = linearize(Double(raw & 0xFF) / 255.0)
        return 0.2126 * r + 0.7152 * g + 0.0722 * b
    }

    /// Computes exact WCAG 2.1 contrast ratio (`1.0`..`21.0`) between two `#RRGGBB` hex colors.
    public static func wcagContrastRatio(_ hexA: String, _ hexB: String) -> Double {
        let la = wcagRelativeLuminance(hex: hexA)
        let lb = wcagRelativeLuminance(hex: hexB)
        let hi = max(la, lb)
        let lo = min(la, lb)
        return (hi + 0.05) / (lo + 0.05)
    }

    private static func linearize(_ channel: Double) -> Double {
        channel <= 0.04045 ? (channel / 12.92) : pow((channel + 0.055) / 1.055, 2.4)
    }
}

// MARK: - Reusable Unthemed SwiftUI Environment Contract

/// Pure, swappable SwiftUI theme resolved from `@ferro/theme@1` tokens.
/// All upstream `FerroIrView` components read exclusively from `@Environment(\.ferroTheme)`.
public struct FerroTheme: Sendable, Equatable {
    public let id: String
    public let name: String
    public let isDark: Bool

    public let canvas: Color
    public let surface: Color
    public let elevated: Color
    public let borderSubtle: Color
    public let borderStrong: Color

    public let textPrimary: Color
    public let textSecondary: Color
    public let textMuted: Color

    public let accent: Color
    public let accentFg: Color
    public let success: Color
    public let warning: Color
    public let danger: Color

    public let displayFamily: String
    public let sansFamily: String
    public let monoFamily: String

    public let radiusSm: CGFloat
    public let radiusMd: CGFloat
    public let radiusLg: CGFloat

    public let spaceXs: CGFloat
    public let spaceSm: CGFloat
    public let spaceMd: CGFloat
    public let spaceLg: CGFloat
    public let spaceXl: CGFloat

    public init(from dto: FerroThemeTokensDTO) {
        self.id = dto.id
        self.name = dto.name
        self.isDark = dto.isDark

        self.canvas = Color(ferroHex: dto.bgCanvas)
        self.surface = Color(ferroHex: dto.bgSurface)
        self.elevated = Color(ferroHex: dto.bgElevated)
        self.borderSubtle = Color(ferroHex: dto.borderSubtle)
        self.borderStrong = Color(ferroHex: dto.borderStrong)

        self.textPrimary = Color(ferroHex: dto.textPrimary)
        self.textSecondary = Color(ferroHex: dto.textSecondary)
        self.textMuted = Color(ferroHex: dto.textMuted)

        self.accent = Color(ferroHex: dto.accent)
        self.accentFg = Color(ferroHex: dto.accentFg)
        self.success = Color(ferroHex: dto.success)
        self.warning = Color(ferroHex: dto.warning)
        self.danger = Color(ferroHex: dto.danger)

        self.displayFamily = Self.extractPrimaryFontFamily(dto.fontDisplay)
        self.sansFamily = Self.extractPrimaryFontFamily(dto.fontSans)
        self.monoFamily = Self.extractPrimaryFontFamily(dto.fontMono)

        let isHC = dto.id == "high-contrast"
        self.radiusSm = dto.radiusSm ?? (isHC ? 3 : 6)
        self.radiusMd = dto.radiusMd ?? (isHC ? 5 : 10)
        self.radiusLg = dto.radiusLg ?? (isHC ? 6 : 12)

        self.spaceXs = 4
        self.spaceSm = 8
        self.spaceMd = 12
        self.spaceLg = 16
        self.spaceXl = 24
    }

    public static let defaultFerro = FerroTheme(from: .ferro)

    /// True when the active theme is the AAA `high-contrast` preset.
    public var isHighContrast: Bool { id == "high-contrast" }

    /// Crisp border color for panels and cards with full-contrast reinforcement on `high-contrast`.
    public var panelBorder: Color {
        isHighContrast ? borderStrong : borderSubtle
    }

    /// Crisp border color for interactive controls (switches, chip groups, progress tracks).
    public var controlBorder: Color {
        isHighContrast ? borderStrong : borderStrong.opacity(0.65)
    }

    public func displayFont(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        if !displayFamily.isEmpty, NSFont(name: displayFamily, size: size) != nil {
            return .custom(displayFamily, size: size).weight(weight)
        }
        return .system(size: size, weight: weight)
    }

    public func bodyFont(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight)
    }

    /// Crisp tabular font for numeric readouts, metrics, and percentages.
    /// Avoids `Syne`'s small geometric `0` glyph that can read like lowercase `o`.
    public func numericFont(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        if !monoFamily.isEmpty, NSFont(name: monoFamily, size: size) != nil {
            return .custom(monoFamily, size: size).weight(weight)
        }
        return .system(size: size, weight: weight).monospacedDigit()
    }

    public func monoFont(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        if !monoFamily.isEmpty, NSFont(name: monoFamily, size: size) != nil {
            return .custom(monoFamily, size: size).weight(weight)
        }
        return .system(size: size, weight: weight, design: .monospaced)
    }

    private static func extractPrimaryFontFamily(_ stack: String) -> String {
        let first = stack.split(separator: ",").first.map(String.init) ?? ""
        let trimmed = first.trimmingCharacters(in: CharacterSet(charactersIn: " \"'"))
        if trimmed.hasPrefix("-") || trimmed.lowercased() == "sf pro" || trimmed.lowercased() == "sans-serif" || trimmed.lowercased() == "monospace" {
            return ""
        }
        return trimmed
    }
}

private struct FerroThemeEnvironmentKey: EnvironmentKey {
    static let defaultValue: FerroTheme = .defaultFerro
}

public extension EnvironmentValues {
    var ferroTheme: FerroTheme {
        get { self[FerroThemeEnvironmentKey.self] }
        set { self[FerroThemeEnvironmentKey.self] = newValue }
    }
}

public extension View {
    /// Applies a `FerroTheme` into the SwiftUI environment and syncs the native color scheme.
    func ferroTheme(_ theme: FerroTheme) -> some View {
        self
            .environment(\.ferroTheme, theme)
            .preferredColorScheme(theme.isDark ? .dark : .light)
    }
}

// MARK: - Hex Color Decoder

public extension Color {
    init(ferroHex hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var raw: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&raw)
        switch cleaned.count {
        case 8:
            let r = Double((raw >> 24) & 0xFF) / 255.0
            let g = Double((raw >> 16) & 0xFF) / 255.0
            let b = Double((raw >> 8) & 0xFF) / 255.0
            let a = Double(raw & 0xFF) / 255.0
            self.init(red: r, green: g, blue: b, opacity: a)
        default:
            let r = Double((raw >> 16) & 0xFF) / 255.0
            let g = Double((raw >> 8) & 0xFF) / 255.0
            let b = Double(raw & 0xFF) / 255.0
            self.init(red: r, green: g, blue: b)
        }
    }
}
