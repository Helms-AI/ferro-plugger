import Foundation
@testable import FerroPluggerSwiftUI

// Frozen schema-v1 inputs for the existing renderer and pixel regression tests.
extension FerroThemeTokensDTO {

    static let ferro = FerroThemeTokensDTO(
        id: "ferro", name: "Ferro", isDark: true,
        bgCanvas: "#0b0d12", bgSurface: "#131720", bgElevated: "#1c212e",
        borderSubtle: "#272e3f", borderStrong: "#3e4860",
        textPrimary: "#f1f5f9", textSecondary: "#a1adbf", textMuted: "#7c879b",
        accent: "#dc2626", accentFg: "#ffffff",
        success: "#34d399", warning: "#fbbf24", danger: "#f87171"
    )

    static let ferroLight = FerroThemeTokensDTO(
        id: "ferro-light", name: "Ferro Light", isDark: false,
        bgCanvas: "#f8fafc", bgSurface: "#ffffff", bgElevated: "#f1f5f9",
        borderSubtle: "#e2e8f0", borderStrong: "#94a3b8",
        textPrimary: "#0f172a", textSecondary: "#475569", textMuted: "#64748b",
        accent: "#b91c1c", accentFg: "#ffffff",
        success: "#15803d", warning: "#b45309", danger: "#b91c1c"
    )

    static let obsidian = FerroThemeTokensDTO(
        id: "obsidian", name: "Obsidian", isDark: true,
        bgCanvas: "#0b0f17", bgSurface: "#121826", bgElevated: "#1b2436",
        borderSubtle: "#243047", borderStrong: "#3b4c6e",
        textPrimary: "#e6edf3", textSecondary: "#9fb0c8", textMuted: "#7c8ea8",
        accent: "#38bdf8", accentFg: "#08121f",
        success: "#34d399", warning: "#fbbf24", danger: "#f87171"
    )

    static let paper = FerroThemeTokensDTO(
        id: "paper", name: "Paper", isDark: false,
        bgCanvas: "#f8fafc", bgSurface: "#ffffff", bgElevated: "#f1f5f9",
        borderSubtle: "#e2e8f0", borderStrong: "#94a3b8",
        textPrimary: "#0f172a", textSecondary: "#475569", textMuted: "#64748b",
        accent: "#1d4ed8", accentFg: "#ffffff",
        success: "#15803d", warning: "#b45309", danger: "#b91c1c"
    )

    static let helms = FerroThemeTokensDTO(
        id: "helms", name: "Helms", isDark: true,
        bgCanvas: "#090d16", bgSurface: "#111827", bgElevated: "#1c2538",
        borderSubtle: "#263248", borderStrong: "#3f5273",
        textPrimary: "#f1f5f9", textSecondary: "#a5b4cf", textMuted: "#7b8ba6",
        accent: "#60a5fa", accentFg: "#07101f",
        success: "#22c55e", warning: "#f59e0b", danger: "#ef4444"
    )

    static let highContrast = FerroThemeTokensDTO(
        id: "high-contrast", name: "High Contrast", isDark: true,
        bgCanvas: "#000000", bgSurface: "#0a0a0a", bgElevated: "#161616",
        borderSubtle: "#767676", borderStrong: "#ffffff",
        textPrimary: "#ffffff", textSecondary: "#e5e5e5", textMuted: "#cccccc",
        accent: "#ffd400", accentFg: "#000000",
        success: "#4ade80", warning: "#fde047", danger: "#ff6b6b",
        radiusSm: 2, radiusMd: 4, radiusLg: 6
    )

    static let allPresets: [FerroThemeTokensDTO] = [
        .ferro, .ferroLight, .obsidian, .paper, .helms, .highContrast,
    ]

    static func preset(for id: String) -> FerroThemeTokensDTO {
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
    static func wcagRelativeLuminance(hex: String) -> Double {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var raw: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&raw)
        let r = linearize(Double((raw >> 16) & 0xFF) / 255.0)
        let g = linearize(Double((raw >> 8) & 0xFF) / 255.0)
        let b = linearize(Double(raw & 0xFF) / 255.0)
        return 0.2126 * r + 0.7152 * g + 0.0722 * b
    }

    /// Computes exact WCAG 2.1 contrast ratio (`1.0`..`21.0`) between two `#RRGGBB` hex colors.
    static func wcagContrastRatio(_ hexA: String, _ hexB: String) -> Double {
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
