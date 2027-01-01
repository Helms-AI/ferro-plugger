import SwiftUI

// MARK: - Ferro UI `swiftui-ir` Schema v1 Typed Wire Contracts

/// Top-level document emitted by `ferro-ui`'s `SwiftUiIrRenderer` (`@ferro/renderer@1`).
public typealias FerroIrDocument = FerroIrDocumentDTO
public typealias FerroRenderEnvelopeDTO = FerroIrEnvelopeDTO

public struct FerroIrDocumentDTO: Decodable, Sendable, Equatable {
    public let schemaVersion: Int
    public let renderer: String
    public let contractId: String
    public let title: String
    public let theme: FerroThemeTokensDTO
    public let nodes: [FerroIrNode]
    public let slots: [String]

    enum CodingKeys: String, CodingKey {
        case renderer, title, theme, nodes, slots
        case schemaVersion = "schema_version"
        case contractId = "contract_id"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.schemaVersion = try c.decode(Int.self, forKey: .schemaVersion)
        self.renderer = try c.decode(String.self, forKey: .renderer)
        self.contractId = try c.decode(String.self, forKey: .contractId)
        self.title = try c.decode(String.self, forKey: .title)
        self.theme = try c.decode(FerroThemeTokensDTO.self, forKey: .theme)
        self.nodes = try c.decodeIfPresent([FerroIrNode].self, forKey: .nodes) ?? []
        self.slots = try c.decodeIfPresent([String].self, forKey: .slots) ?? []
    }
}

/// Optional MVU envelope wrapping a `FerroIrDocumentDTO` over stdio NDJSON.
public struct FerroIrEnvelopeDTO: Decodable, Sendable, Equatable {
    public let kind: String
    public let screen: String?
    public let pillar: String?
    public let theme: String?
    public let auditOk: Bool?
    public let ir: FerroIrDocumentDTO

    enum CodingKeys: String, CodingKey {
        case kind, screen, pillar, theme, ir
        case auditOk = "audit_ok"
    }
}

/// Typed user interaction emitted from `FerroIrView` back to the Ferro MVU host.
public enum FerroIrAction: Sendable, Equatable {
    case button(id: String, actionId: String)
    case toggle(id: String, actionId: String, checked: Bool)
    case inputChange(id: String, actionId: String, value: String)
    case selectOption(id: String, actionId: String, value: String)
    case selectNav(id: String)

    /// Encodes this interaction into the canonical stdio NDJSON wire command expected by pure-Ferro MVU cores.
    public func toBridgeCommandDictionary() -> [String: String] {
        switch self {
        case .button(_, let actionId):
            return ["op": "action", "id": actionId]
        case .toggle(let id, _, let checked):
            return ["op": "toggle", "id": id, "checked": checked ? "true" : "false"]
        case .inputChange(let id, _, let value):
            return ["op": "input", "id": id, "value": value]
        case .selectOption(let id, _, let value):
            return ["op": "select", "id": id, "value": value]
        case .selectNav(let id):
            return ["op": "nav", "screen": id]
        }
    }
}

/// Composable callback router supporting unified MVU `onAction` alongside granular `onToggle`/`onSelect` handlers.
public struct FerroIrActionRouter: Sendable {
    public var onAction: @Sendable (FerroIrAction) -> Void
    public var onToggle: (@Sendable (String, Bool) -> Void)?
    public var onSelect: (@Sendable (String, String) -> Void)?

    public init(
        onAction: @escaping @Sendable (FerroIrAction) -> Void = { _ in },
        onToggle: (@Sendable (String, Bool) -> Void)? = nil,
        onSelect: (@Sendable (String, String) -> Void)? = nil
    ) {
        self.onAction = onAction
        self.onToggle = onToggle
        self.onSelect = onSelect
    }

    public func dispatch(_ action: FerroIrAction) {
        onAction(action)
        switch action {
        case .toggle(let id, _, let checked):
            onToggle?(id, checked)
        case .selectOption(let id, _, let value):
            onSelect?(id, value)
        default:
            break
        }
    }
}

// MARK: - Node Payload Structs (Schema v1)

public struct FerroTextNode: Decodable, Sendable, Equatable {
    public let content: String
    public let variant: String

    public init(content: String, variant: String = "body") {
        self.content = content
        self.variant = variant
    }
}

public struct FerroButtonNode: Decodable, Sendable, Equatable, Identifiable {
    public let id: String
    public let label: String
    public let tone: String
    public let actionId: String
    public let disabled: Bool

    enum CodingKeys: String, CodingKey {
        case id, label, tone, disabled
        case actionId = "action_id"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        self.label = try c.decode(String.self, forKey: .label)
        self.tone = try c.decodeIfPresent(String.self, forKey: .tone) ?? "secondary"
        self.actionId = try c.decodeIfPresent(String.self, forKey: .actionId) ?? self.id
        self.disabled = try c.decodeIfPresent(Bool.self, forKey: .disabled) ?? false
    }
}

public struct FerroBadgeNode: Decodable, Sendable, Equatable {
    public let label: String
    public let badgeKind: String

    enum CodingKeys: String, CodingKey {
        case label
        case badgeKind = "badge_kind"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.label = try c.decode(String.self, forKey: .label)
        self.badgeKind = try c.decodeIfPresent(String.self, forKey: .badgeKind) ?? "category"
    }
}

public struct FerroToggleNode: Decodable, Sendable, Equatable, Identifiable {
    public let id: String
    public let label: String
    public let actionId: String
    public let checked: Bool
    public let protectedLock: Bool

    enum CodingKeys: String, CodingKey {
        case id, label, checked
        case actionId = "action_id"
        case protectedLock = "protected_lock"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        self.label = try c.decode(String.self, forKey: .label)
        self.actionId = try c.decodeIfPresent(String.self, forKey: .actionId) ?? self.id
        self.checked = try c.decodeIfPresent(Bool.self, forKey: .checked) ?? false
        self.protectedLock = try c.decodeIfPresent(Bool.self, forKey: .protectedLock) ?? false
    }
}

public struct FerroFormFieldNode: Decodable, Sendable, Equatable, Identifiable {
    public let id: String
    public let label: String
    public let placeholder: String
    public let value: String
    public let errorMsg: String
    public let helpText: String
    public let actionId: String

    enum CodingKeys: String, CodingKey {
        case id, label, placeholder, value
        case errorMsg = "error_msg"
        case helpText = "help_text"
        case actionId = "action_id"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        self.label = try c.decodeIfPresent(String.self, forKey: .label) ?? ""
        self.placeholder = try c.decodeIfPresent(String.self, forKey: .placeholder) ?? ""
        self.value = try c.decodeIfPresent(String.self, forKey: .value) ?? ""
        self.errorMsg = try c.decodeIfPresent(String.self, forKey: .errorMsg) ?? ""
        self.helpText = try c.decodeIfPresent(String.self, forKey: .helpText) ?? ""
        self.actionId = try c.decodeIfPresent(String.self, forKey: .actionId) ?? self.id
    }
}

public struct FerroMetricCardNode: Decodable, Sendable, Equatable {
    public let label: String
    public let value: String
    public let detail: String

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.label = try c.decode(String.self, forKey: .label)
        self.value = try c.decode(String.self, forKey: .value)
        self.detail = try c.decodeIfPresent(String.self, forKey: .detail) ?? ""
    }

    enum CodingKeys: String, CodingKey { case label, value, detail }
}

public struct FerroListRowNode: Decodable, Sendable, Equatable, Identifiable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let badgeCount: Int
    public let badges: [FerroBadgeNode]
    public let actions: [FerroButtonNode]

    enum CodingKeys: String, CodingKey {
        case id, title, subtitle, badges, actions
        case badgeCount = "badge_count"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        self.title = try c.decode(String.self, forKey: .title)
        self.subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle) ?? ""
        self.badgeCount = try c.decodeIfPresent(Int.self, forKey: .badgeCount) ?? 0
        self.badges = try c.decodeIfPresent([FerroBadgeNode].self, forKey: .badges) ?? []
        self.actions = try c.decodeIfPresent([FerroButtonNode].self, forKey: .actions) ?? []
    }
}

public struct FerroDataTableNode: Decodable, Sendable, Equatable, Identifiable {
    public let id: String
    public let rowCount: Int
    public let columns: [String]
    public let rows: [FerroListRowNode]

    enum CodingKeys: String, CodingKey {
        case id, columns, rows
        case rowCount = "row_count"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        self.rowCount = try c.decodeIfPresent(Int.self, forKey: .rowCount) ?? 0
        self.columns = try c.decodeIfPresent([String].self, forKey: .columns) ?? []
        self.rows = try c.decodeIfPresent([FerroListRowNode].self, forKey: .rows) ?? []
    }
}

public struct FerroStatusBannerNode: Decodable, Sendable, Equatable {
    public let tone: String
    public let message: String

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.tone = try c.decodeIfPresent(String.self, forKey: .tone) ?? "info"
        self.message = try c.decode(String.self, forKey: .message)
    }

    enum CodingKeys: String, CodingKey { case tone, message }
}

public struct FerroDividerNode: Decodable, Sendable, Equatable {
    public let label: String

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.label = try c.decodeIfPresent(String.self, forKey: .label) ?? ""
    }

    enum CodingKeys: String, CodingKey { case label }
}

public struct FerroStackNode: Decodable, Sendable, Equatable {
    public let gap: CGFloat
    public let horizontal: Bool
    public let children: [FerroIrNode]

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.gap = try c.decodeIfPresent(CGFloat.self, forKey: .gap) ?? 8
        self.horizontal = try c.decodeIfPresent(Bool.self, forKey: .horizontal) ?? false
        self.children = try c.decodeIfPresent([FerroIrNode].self, forKey: .children) ?? []
    }

    enum CodingKeys: String, CodingKey { case gap, horizontal, children }
}

public struct FerroPickerOptionDTO: Decodable, Sendable, Equatable, Hashable, Identifiable {
    public let value: String
    public let label: String
    public var id: String { value }

    public init(value: String, label: String) {
        self.value = value
        self.label = label
    }
}

public struct FerroPickerNode: Decodable, Sendable, Equatable, Identifiable {
    public let id: String
    public let label: String
    public let selected: String
    public let actionId: String
    public let disabled: Bool
    public let style: String
    public let options: [FerroPickerOptionDTO]

    enum CodingKeys: String, CodingKey {
        case id, label, selected, disabled, style, options
        case actionId = "action_id"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        self.label = try c.decodeIfPresent(String.self, forKey: .label) ?? ""
        self.selected = try c.decodeIfPresent(String.self, forKey: .selected) ?? ""
        self.actionId = try c.decodeIfPresent(String.self, forKey: .actionId) ?? self.id
        self.disabled = try c.decodeIfPresent(Bool.self, forKey: .disabled) ?? false
        self.style = try c.decodeIfPresent(String.self, forKey: .style) ?? "menu"
        self.options = try c.decodeIfPresent([FerroPickerOptionDTO].self, forKey: .options) ?? []
    }
}

public struct FerroProgressNode: Decodable, Sendable, Equatable, Identifiable {
    public let id: String
    public let label: String
    public let value: Int
    public let maxValue: Int
    public let percent: Int
    public let style: String
    public let detail: String

    enum CodingKeys: String, CodingKey {
        case id, label, value, percent, style, detail
        case maxValue = "max_value"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        self.label = try c.decodeIfPresent(String.self, forKey: .label) ?? ""
        self.value = try c.decodeIfPresent(Int.self, forKey: .value) ?? 0
        self.maxValue = try c.decodeIfPresent(Int.self, forKey: .maxValue) ?? 100
        let computed = self.maxValue > 0 ? min(100, max(0, (self.value * 100) / self.maxValue)) : 0
        self.percent = try c.decodeIfPresent(Int.self, forKey: .percent) ?? computed
        self.style = try c.decodeIfPresent(String.self, forKey: .style) ?? "linear"
        self.detail = try c.decodeIfPresent(String.self, forKey: .detail) ?? ""
    }

    public var fraction: Double {
        guard maxValue > 0 else { return 0 }
        return min(1.0, max(0.0, Double(value) / Double(maxValue)))
    }
}

public struct FerroToolbarNode: Decodable, Sendable, Equatable, Identifiable {
    public let id: String
    public let items: [FerroIrNode]
}

public struct FerroSidebarNavItemDTO: Decodable, Sendable, Equatable, Identifiable {
    public let id: String
    public let label: String
    public let active: Bool
}

public struct FerroSidebarNavNode: Decodable, Sendable, Equatable {
    public let title: String
    public let itemCount: Int
    public let items: [FerroSidebarNavItemDTO]

    enum CodingKeys: String, CodingKey {
        case title, items
        case itemCount = "item_count"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.title = try c.decodeIfPresent(String.self, forKey: .title) ?? ""
        self.itemCount = try c.decodeIfPresent(Int.self, forKey: .itemCount) ?? 0
        self.items = try c.decodeIfPresent([FerroSidebarNavItemDTO].self, forKey: .items) ?? []
    }
}

public struct FerroSplitPaneNode: Decodable, Sendable, Equatable {
    public let sidebarWidth: CGFloat
    public let minCenterWidth: CGFloat
    public let sidebar: [FerroIrNode]
    public let center: [FerroIrNode]

    enum CodingKeys: String, CodingKey {
        case sidebar, center
        case sidebarWidth = "sidebar_width"
        case minCenterWidth = "min_center_width"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.sidebarWidth = try c.decodeIfPresent(CGFloat.self, forKey: .sidebarWidth) ?? 248
        self.minCenterWidth = try c.decodeIfPresent(CGFloat.self, forKey: .minCenterWidth) ?? 480
        self.sidebar = try c.decodeIfPresent([FerroIrNode].self, forKey: .sidebar) ?? []
        self.center = try c.decodeIfPresent([FerroIrNode].self, forKey: .center) ?? []
    }
}

public struct FerroInspectorNode: Decodable, Sendable, Equatable {
    public let title: String
    public let sections: [FerroIrNode]
}

public struct FerroCustomNode: Decodable, Sendable, Equatable, Identifiable {
    public let controlKind: String
    public let id: String
    public let slot: String
    public let propsJson: String
    public let fallbackText: String

    enum CodingKeys: String, CodingKey {
        case id, slot
        case controlKind = "control_kind"
        case propsJson = "props_json"
        case fallbackText = "fallback_text"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.controlKind = try c.decodeIfPresent(String.self, forKey: .controlKind) ?? "custom"
        self.id = try c.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        self.slot = try c.decodeIfPresent(String.self, forKey: .slot) ?? ""
        self.propsJson = try c.decodeIfPresent(String.self, forKey: .propsJson) ?? "{}"
        self.fallbackText = try c.decodeIfPresent(String.self, forKey: .fallbackText) ?? ""
    }
}

// MARK: - Discriminated Composite IR Node

public indirect enum FerroIrNode: Decodable, Sendable, Equatable {
    case text(FerroTextNode)
    case button(FerroButtonNode)
    case badge(FerroBadgeNode)
    case toggle(FerroToggleNode)
    case formField(FerroFormFieldNode)
    case metricCard(FerroMetricCardNode)
    case listRow(FerroListRowNode)
    case dataTable(FerroDataTableNode)
    case statusBanner(FerroStatusBannerNode)
    case divider(FerroDividerNode)
    case stack(FerroStackNode)
    case picker(FerroPickerNode)
    case progress(FerroProgressNode)
    case toolbar(FerroToolbarNode)
    case sidebarNav(FerroSidebarNavNode)
    case splitPane(FerroSplitPaneNode)
    case inspector(FerroInspectorNode)
    case custom(FerroCustomNode)
    case unknown(kind: String)

    enum KindKey: String, CodingKey { case kind }

    public init(from decoder: Decoder) throws {
        let kc = try decoder.container(keyedBy: KindKey.self)
        let kind = try kc.decode(String.self, forKey: .kind)
        switch kind {
        case "text": self = .text(try FerroTextNode(from: decoder))
        case "button": self = .button(try FerroButtonNode(from: decoder))
        case "badge": self = .badge(try FerroBadgeNode(from: decoder))
        case "toggle": self = .toggle(try FerroToggleNode(from: decoder))
        case "form_field": self = .formField(try FerroFormFieldNode(from: decoder))
        case "metric_card": self = .metricCard(try FerroMetricCardNode(from: decoder))
        case "list_row": self = .listRow(try FerroListRowNode(from: decoder))
        case "data_table": self = .dataTable(try FerroDataTableNode(from: decoder))
        case "status_banner": self = .statusBanner(try FerroStatusBannerNode(from: decoder))
        case "divider": self = .divider(try FerroDividerNode(from: decoder))
        case "stack": self = .stack(try FerroStackNode(from: decoder))
        case "picker": self = .picker(try FerroPickerNode(from: decoder))
        case "progress": self = .progress(try FerroProgressNode(from: decoder))
        case "toolbar": self = .toolbar(try FerroToolbarNode(from: decoder))
        case "sidebar_nav": self = .sidebarNav(try FerroSidebarNavNode(from: decoder))
        case "split_pane": self = .splitPane(try FerroSplitPaneNode(from: decoder))
        case "inspector": self = .inspector(try FerroInspectorNode(from: decoder))
        case "custom": self = .custom(try FerroCustomNode(from: decoder))
        default: self = .unknown(kind: kind)
        }
    }
}

// MARK: - Reusable Unthemed Popover Dropdown (100% Theme-Stylized, Zero System NSMenu)

/// Generic, 100% theme-stylized popover dropdown driven exclusively by `@Environment(\.ferroTheme)`.
/// Replaces native macOS `Picker`/`NSMenu` so trigger and dropdown menu never fall back to system chrome.
public struct ThemedMenuPicker<T: Hashable & Sendable>: View {
    public struct Option: Identifiable, Sendable {
        public let value: T
        public let label: String
        public var id: T { value }

        public init(value: T, label: String) {
            self.value = value
            self.label = label
        }
    }

    @Environment(\.ferroTheme) private var theme

    public let selection: T
    public let options: [Option]
    public var disabled: Bool = false
    public var minWidth: CGFloat = 156
    public let onSelect: (T) -> Void

    @State private var isOpen: Bool = false
    @State private var hoveredValue: T?

    public init(
        selection: T,
        options: [Option],
        disabled: Bool = false,
        minWidth: CGFloat = 156,
        onSelect: @escaping (T) -> Void
    ) {
        self.selection = selection
        self.options = options
        self.disabled = disabled
        self.minWidth = minWidth
        self.onSelect = onSelect
    }

    private var selectedLabel: String {
        options.first(where: { $0.value == selection })?.label ?? "Select"
    }

    public var body: some View {
        Button {
            guard !disabled else { return }
            withAnimation(.easeInOut(duration: 0.14)) {
                isOpen.toggle()
            }
        } label: {
            HStack(spacing: 8) {
                Text(selectedLabel)
                    .font(theme.bodyFont(12.5, weight: .medium))
                    .foregroundStyle(disabled ? theme.textMuted : theme.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Spacer(minLength: 4)
                Image(systemName: "chevron.down")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(isOpen ? theme.accent : theme.textSecondary)
                    .rotationEffect(.degrees(isOpen ? 180 : 0))
                    .animation(.easeInOut(duration: 0.14), value: isOpen)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .frame(minWidth: minWidth, alignment: .leading)
            .fixedSize(horizontal: true, vertical: false)
            .background(
                RoundedRectangle(cornerRadius: theme.radiusSm, style: .continuous)
                    .fill(disabled ? theme.surface : theme.elevated)
            )
            .overlay(
                RoundedRectangle(cornerRadius: theme.radiusSm, style: .continuous)
                    .strokeBorder(
                        isOpen ? theme.accent : (disabled ? theme.borderSubtle : theme.borderStrong),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
        .allowsHitTesting(!disabled)
        .accessibilityValue(disabled ? "Disabled" : selectedLabel)
        .popover(isPresented: $isOpen, arrowEdge: .bottom) {
            dropdownPanel
                .environment(\.ferroTheme, theme)
                .preferredColorScheme(theme.isDark ? .dark : .light)
                .presentationCompactAdaptation(.popover)
                .presentationBackground(theme.surface)
        }
    }

    private var dropdownPanel: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(options) { option in
                let isSelected = option.value == selection
                let isHovered = hoveredValue == option.value
                Button {
                    isOpen = false
                    if option.value != selection {
                        onSelect(option.value)
                    }
                } label: {
                    HStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                            .fill(isSelected ? theme.accent : Color.clear)
                            .frame(width: 3, height: 16)
                        Text(option.label)
                            .font(theme.bodyFont(12.5, weight: isSelected ? .semibold : .regular))
                            .foregroundStyle(isSelected ? theme.textPrimary : theme.textSecondary)
                            .lineLimit(1)
                        Spacer(minLength: 10)
                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.system(size: 10.5, weight: .bold))
                                .foregroundStyle(theme.accent)
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .frame(minWidth: max(minWidth, 176), alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: theme.radiusSm, style: .continuous)
                            .fill(
                                isSelected
                                    ? theme.accent.opacity(0.14)
                                    : (isHovered ? theme.elevated : Color.clear)
                            )
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .onHover { hovering in
                    hoveredValue = hovering ? option.value : (hoveredValue == option.value ? nil : hoveredValue)
                }
            }
        }
        .padding(6)
        .background(
            RoundedRectangle(cornerRadius: theme.radiusMd, style: .continuous)
                .fill(theme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: theme.radiusMd, style: .continuous)
                .strokeBorder(theme.borderStrong, lineWidth: 1)
        )
    }
}

// MARK: - Reusable Unthemed Segmented Chip Group (`"style": "segmented"`)

/// Unthemed horizontal category/segment filter strip driven exclusively by `@Environment(\.ferroTheme)`.
public struct FerroIrChipGroup<T: Hashable & Sendable>: View {
    public typealias Option = ThemedMenuPicker<T>.Option

    @Environment(\.ferroTheme) private var theme

    public let selection: T
    public let options: [Option]
    public var disabled: Bool = false
    public let onSelect: (T) -> Void

    @State private var hoveredValue: T?

    public init(
        selection: T,
        options: [Option],
        disabled: Bool = false,
        onSelect: @escaping (T) -> Void
    ) {
        self.selection = selection
        self.options = options
        self.disabled = disabled
        self.onSelect = onSelect
    }

    public var body: some View {
        HStack(spacing: 3) {
            ForEach(options) { option in
                let isSelected = option.value == selection
                let isHovered = hoveredValue == option.value
                Button {
                    guard !disabled, option.value != selection else { return }
                    onSelect(option.value)
                } label: {
                    Text(option.label)
                        .font(theme.bodyFont(12, weight: isSelected ? .semibold : .medium))
                        .foregroundStyle(
                            isSelected
                                ? theme.accentFg
                                : (isHovered ? theme.textPrimary : theme.textSecondary)
                        )
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            RoundedRectangle(cornerRadius: max(2, theme.radiusSm - 1), style: .continuous)
                                .fill(
                                    isSelected
                                        ? theme.accent
                                        : (isHovered ? theme.elevated : Color.clear)
                                )
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .allowsHitTesting(!disabled)
                .onHover { hovering in
                    hoveredValue = hovering ? option.value : (hoveredValue == option.value ? nil : hoveredValue)
                }
            }
        }
        .padding(3)
        .background(
            RoundedRectangle(cornerRadius: theme.radiusSm, style: .continuous)
                .fill(theme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: theme.radiusSm, style: .continuous)
                .strokeBorder(theme.controlBorder, lineWidth: theme.isHighContrast ? 1.5 : 1)
        )
        .opacity(disabled ? 0.55 : 1.0)
    }
}

// MARK: - Reusable Unthemed Switch Control (Zero Native Toggle Fallback)

/// Unthemed capsule switch driven exclusively by `@Environment(\.ferroTheme)`.
/// Delivers unmistakable `ON` (`theme.accent` fill + `theme.accentFg` thumb) vs `OFF` (`theme.elevated` fill +
/// `theme.borderStrong` border) contrast across dark, light, and high-contrast themes.
public struct ThemedSwitch: View {
    @Environment(\.ferroTheme) private var theme

    public let isOn: Bool
    public var disabled: Bool = false
    public var protectedLock: Bool = false
    public var onToggle: (Bool) -> Void

    @State private var isHovered: Bool = false

    public init(
        isOn: Bool,
        disabled: Bool = false,
        protectedLock: Bool = false,
        onToggle: @escaping (Bool) -> Void
    ) {
        self.isOn = isOn
        self.disabled = disabled
        self.protectedLock = protectedLock
        self.onToggle = onToggle
    }

    public init(
        isOn: Binding<Bool>,
        disabled: Bool = false,
        protectedLock: Bool = false
    ) {
        self.isOn = isOn.wrappedValue
        self.disabled = disabled
        self.protectedLock = protectedLock
        self.onToggle = { next in isOn.wrappedValue = next }
    }

    private var trackFill: Color {
        isOn ? theme.accent : theme.elevated
    }

    private var trackBorder: Color {
        if isOn {
            return theme.accent
        }
        return (isHovered && !disabled && !protectedLock) ? theme.textSecondary : theme.borderStrong
    }

    private var thumbFill: Color {
        if isOn {
            return theme.accentFg
        }
        return theme.isDark ? theme.textPrimary : theme.surface
    }

    private var thumbBorder: Color {
        isOn ? theme.accent.opacity(0.20) : theme.borderStrong
    }

    public var body: some View {
        Button {
            guard !disabled, !protectedLock else { return }
            withAnimation(.easeInOut(duration: 0.14)) {
                onToggle(!isOn)
            }
        } label: {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule(style: .continuous)
                    .fill(trackFill)
                    .frame(width: 38, height: 22)
                    .overlay(
                        Capsule(style: .continuous)
                            .strokeBorder(trackBorder, lineWidth: isOn ? 1 : 1.5)
                    )

                Circle()
                    .fill(thumbFill)
                    .frame(width: 16, height: 16)
                    .overlay(
                        Circle()
                            .strokeBorder(thumbBorder, lineWidth: isOn ? 0.5 : 1.25)
                    )
                    .overlay {
                        if protectedLock {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundStyle(isOn ? theme.accent : theme.textMuted)
                        }
                    }
                    .padding(3)
            }
            .contentShape(Capsule(style: .continuous))
        }
        .buttonStyle(.plain)
        .allowsHitTesting(!(disabled || protectedLock))
        .opacity(disabled && !protectedLock ? 0.65 : 1.0)
        .onHover { hovering in
            isHovered = hovering
        }
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityValue(protectedLock ? (isOn ? "On, Protected" : "Protected") : (isOn ? "On" : "Off"))
    }
}

// MARK: - Zero-WebView Native SwiftUI IR Interpreter

/// Renders a full `FerroIrDocumentDTO` (applying its engine-resolved tokens to `@Environment(\.ferroTheme)`).
public struct FerroIrDocumentView: View {
    @Environment(\.ferroAppearance) private var appearance
    public let document: FerroIrDocumentDTO
    public var onAction: (FerroIrAction) -> Void
    public var onToggle: ((String, Bool) -> Void)?
    public var onSelect: ((String, String) -> Void)?
    public var customRenderer: ((FerroCustomNode) -> AnyView?)?

    public init(
        document: FerroIrDocumentDTO,
        onAction: @escaping (FerroIrAction) -> Void = { _ in },
        onToggle: ((String, Bool) -> Void)? = nil,
        onSelect: ((String, String) -> Void)? = nil,
        customRenderer: ((FerroCustomNode) -> AnyView?)? = nil
    ) {
        self.document = document
        self.onAction = onAction
        self.onToggle = onToggle
        self.onSelect = onSelect
        self.customRenderer = customRenderer
    }

    private func handleAction(_ action: FerroIrAction) {
        onAction(action)
        switch action {
        case .toggle(let id, _, let checked):
            onToggle?(id, checked)
        case .selectOption(let id, _, let value):
            onSelect?(id, value)
        default:
            break
        }
    }

    public var body: some View {
        let resolvedTheme = appearance?.snapshot?.theme ?? FerroTheme(from: document.theme)
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(document.nodes.enumerated()), id: \.offset) { _, node in
                FerroIrView(node: node, onAction: handleAction, customRenderer: customRenderer)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(resolvedTheme.canvas)
        .ferroTheme(resolvedTheme)
    }
}

/// Zero-WebView native SwiftUI interpreter for every `ferro-ui` `swiftui-ir` schema v1 node.
/// Driven strictly by `@Environment(\.ferroTheme)` with zero hardcoded colors or fonts.
public struct FerroIrView: View {
    @Environment(\.ferroTheme) private var theme

    public let node: FerroIrNode
    public var onAction: (FerroIrAction) -> Void
    public var customRenderer: ((FerroCustomNode) -> AnyView?)?

    public init(
        node: FerroIrNode,
        onAction: @escaping (FerroIrAction) -> Void = { _ in },
        customRenderer: ((FerroCustomNode) -> AnyView?)? = nil
    ) {
        self.node = node
        self.onAction = onAction
        self.customRenderer = customRenderer
    }

    public var body: some View {
        switch node {
        case .text(let n):
            FerroIrTextAtom(node: n)
        case .button(let n):
            FerroIrButtonAtom(node: n, onAction: onAction)
        case .badge(let n):
            FerroIrBadgeAtom(node: n)
        case .toggle(let n):
            FerroIrToggleAtom(node: n, onAction: onAction)
        case .formField(let n):
            FerroIrFormFieldMolecule(node: n, onAction: onAction)
        case .metricCard(let n):
            FerroIrMetricCardMolecule(node: n)
        case .listRow(let n):
            FerroIrListRowMolecule(node: n, onAction: onAction)
        case .dataTable(let n):
            FerroIrDataTableOrganism(node: n, onAction: onAction)
        case .statusBanner(let n):
            FerroIrStatusBannerMolecule(node: n)
        case .divider(let n):
            FerroIrDividerAtom(node: n)
        case .stack(let n):
            FerroIrStackOrganism(node: n, onAction: onAction, customRenderer: customRenderer)
        case .picker(let n):
            FerroIrPickerMolecule(node: n, onAction: onAction)
        case .progress(let n):
            FerroIrProgressMolecule(node: n)
        case .toolbar(let n):
            FerroIrToolbarOrganism(node: n, onAction: onAction, customRenderer: customRenderer)
        case .sidebarNav(let n):
            FerroIrSidebarNavOrganism(node: n, onAction: onAction)
        case .splitPane(let n):
            FerroIrSplitPaneOrganism(node: n, onAction: onAction, customRenderer: customRenderer)
        case .inspector(let n):
            FerroIrInspectorOrganism(node: n, onAction: onAction, customRenderer: customRenderer)
        case .custom(let n):
            if let rendered = customRenderer?(n) {
                rendered
            } else {
                FerroIrCustomFallback(node: n)
            }
        case .unknown:
            EmptyView()
        }
    }
}

// MARK: - Atoms (Driven strictly by @Environment(\.ferroTheme))

private struct FerroIrTextAtom: View {
    @Environment(\.ferroTheme) private var theme
    let node: FerroTextNode

    var body: some View {
        switch node.variant {
        case "heading":
            Text(node.content)
                .font(theme.displayFont(17, weight: .bold))
                .foregroundStyle(theme.textPrimary)
        case "caption":
            Text(node.content)
                .font(theme.bodyFont(11.5, weight: .medium))
                .foregroundStyle(theme.textMuted)
        case "code":
            Text(node.content)
                .font(theme.monoFont(12))
                .foregroundStyle(theme.textPrimary)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(
                    RoundedRectangle(cornerRadius: theme.radiusSm, style: .continuous)
                        .fill(theme.elevated)
                )
        default:
            Text(node.content)
                .font(theme.bodyFont(13))
                .foregroundStyle(theme.textSecondary)
        }
    }
}

private struct FerroIrButtonAtom: View {
    @Environment(\.ferroTheme) private var theme
    let node: FerroButtonNode
    let onAction: (FerroIrAction) -> Void

    var body: some View {
        let labelView = Text(node.label)
            .font(theme.bodyFont(12.5, weight: node.disabled ? .regular : (node.tone == "primary" ? .semibold : .medium)))
            .foregroundStyle(foregroundColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: theme.buttonRadius, style: .continuous)
                    .fill(backgroundColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: theme.buttonRadius, style: .continuous)
                    .strokeBorder(borderColor, lineWidth: borderWidth)
            )

        if node.disabled {
            // Avoid macOS `.disabled(true)` double-dimming `theme.textMuted` below WCAG AA contrast.
            labelView
                .allowsHitTesting(false)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isButton)
                .accessibilityValue("Disabled")
        } else {
            Button {
                onAction(.button(id: node.id, actionId: node.actionId))
            } label: {
                labelView
            }
            .buttonStyle(.plain)
        }
    }

    private var foregroundColor: Color {
        if node.disabled { return theme.textMuted }
        switch node.tone {
        case "primary": return theme.accentFg
        case "danger": return theme.danger
        case "ghost": return theme.textSecondary
        default: return theme.textPrimary
        }
    }

    private var backgroundColor: Color {
        if node.disabled { return theme.surface }
        switch node.tone {
        case "primary": return theme.accent
        case "danger": return theme.danger.opacity(0.14)
        case "ghost": return Color.clear
        default: return theme.elevated
        }
    }

    private var borderColor: Color {
        if node.disabled {
            return theme.isDark ? theme.borderSubtle : theme.borderStrong.opacity(0.45)
        }
        switch node.tone {
        case "primary": return Color.clear
        case "danger": return theme.danger.opacity(0.55)
        case "ghost": return Color.clear
        default: return theme.borderStrong
        }
    }

    private var borderWidth: CGFloat {
        (node.tone == "primary" || node.tone == "ghost") && !node.disabled ? 0 : 1
    }
}

private struct FerroIrBadgeAtom: View {
    @Environment(\.ferroTheme) private var theme
    let node: FerroBadgeNode

    var body: some View {
        let isStatus = node.badgeKind == "status"
        HStack(spacing: 5) {
            if isStatus {
                Circle()
                    .fill(theme.success)
                    .frame(width: 6, height: 6)
            }
            Text(node.label)
                .font(theme.monoFont(11, weight: .medium))
                .foregroundStyle(isStatus ? theme.success : theme.textSecondary)
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 2.5)
        .background(
            RoundedRectangle(cornerRadius: theme.badgeRadius, style: .continuous)
                .fill(isStatus ? theme.success.opacity(0.12) : theme.surface)
        )
    }
}

private struct FerroIrToggleAtom: View {
    @Environment(\.ferroTheme) private var theme
    let node: FerroToggleNode
    let onAction: (FerroIrAction) -> Void

    @State private var localChecked: Bool

    init(node: FerroToggleNode, onAction: @escaping (FerroIrAction) -> Void) {
        self.node = node
        self.onAction = onAction
        self._localChecked = State(initialValue: node.checked)
    }

    var body: some View {
        HStack(spacing: 10) {
            Text(node.label)
                .font(theme.bodyFont(13, weight: .medium))
                .foregroundStyle(theme.textPrimary)
            Spacer(minLength: 8)
            if node.protectedLock {
                HStack(spacing: 5) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 10.5, weight: .semibold))
                    Text(node.checked ? "On · Protected" : "Protected")
                        .font(theme.monoFont(11, weight: .medium))
                }
                .foregroundStyle(theme.textSecondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(
                    RoundedRectangle(cornerRadius: theme.radiusSm, style: .continuous)
                        .fill(theme.elevated)
                )
            } else {
                ThemedSwitch(isOn: localChecked) { newVal in
                    localChecked = newVal
                    onAction(.toggle(id: node.id, actionId: node.actionId, checked: newVal))
                }
            }
        }
        .onChange(of: node.checked) { _, updated in
            localChecked = updated
        }
    }
}

private struct FerroIrDividerAtom: View {
    @Environment(\.ferroTheme) private var theme
    let node: FerroDividerNode

    var body: some View {
        HStack(spacing: 8) {
            Rectangle()
                .fill(theme.borderSubtle)
                .frame(height: 1)
            if !node.label.isEmpty {
                Text(node.label)
                    .font(theme.bodyFont(11, weight: .medium))
                    .foregroundStyle(theme.textMuted)
                Rectangle()
                    .fill(theme.borderSubtle)
                    .frame(height: 1)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Molecules

private struct FerroIrFormFieldMolecule: View {
    @Environment(\.ferroTheme) private var theme
    let node: FerroFormFieldNode
    let onAction: (FerroIrAction) -> Void

    @State private var textValue: String

    init(node: FerroFormFieldNode, onAction: @escaping (FerroIrAction) -> Void) {
        self.node = node
        self.onAction = onAction
        self._textValue = State(initialValue: node.value)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            if !node.label.isEmpty {
                Text(node.label)
                    .font(theme.bodyFont(12, weight: .semibold))
                    .foregroundStyle(theme.textSecondary)
            }
            TextField(node.placeholder, text: $textValue)
                .textFieldStyle(.plain)
                .font(theme.bodyFont(13))
                .foregroundStyle(theme.textPrimary)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(
                    RoundedRectangle(cornerRadius: theme.inputRadius, style: .continuous)
                        .fill(theme.surface)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: theme.inputRadius, style: .continuous)
                        .strokeBorder(node.errorMsg.isEmpty ? theme.borderSubtle : theme.danger, lineWidth: 1)
                )
                .onChange(of: textValue) { _, updated in
                    onAction(.inputChange(id: node.id, actionId: node.actionId, value: updated))
                }
            if !node.errorMsg.isEmpty {
                Text(node.errorMsg)
                    .font(theme.bodyFont(11.5, weight: .medium))
                    .foregroundStyle(theme.danger)
            } else if !node.helpText.isEmpty {
                Text(node.helpText)
                    .font(theme.bodyFont(11.5))
                    .foregroundStyle(theme.textMuted)
            }
        }
        .onChange(of: node.value) { _, updated in
            if textValue != updated { textValue = updated }
        }
    }
}

private struct FerroIrPickerMolecule: View {
    @Environment(\.ferroTheme) private var theme
    let node: FerroPickerNode
    let onAction: (FerroIrAction) -> Void

    @State private var selectedValue: String

    init(node: FerroPickerNode, onAction: @escaping (FerroIrAction) -> Void) {
        self.node = node
        self.onAction = onAction
        self._selectedValue = State(initialValue: node.selected)
    }

    var body: some View {
        let opts = node.options.map { ThemedMenuPicker<String>.Option(value: $0.value, label: $0.label) }
        VStack(alignment: .leading, spacing: 5) {
            if !node.label.isEmpty {
                Text(node.label)
                    .font(theme.bodyFont(12, weight: .semibold))
                    .foregroundStyle(theme.textSecondary)
            }
            if node.style == "segmented" {
                FerroIrChipGroup(
                    selection: selectedValue,
                    options: opts,
                    disabled: node.disabled
                ) { next in
                    selectedValue = next
                    onAction(.selectOption(id: node.id, actionId: node.actionId, value: next))
                }
            } else {
                ThemedMenuPicker(
                    selection: selectedValue,
                    options: opts,
                    disabled: node.disabled
                ) { next in
                    selectedValue = next
                    onAction(.selectOption(id: node.id, actionId: node.actionId, value: next))
                }
            }
        }
        .onChange(of: node.selected) { _, updated in
            selectedValue = updated
        }
    }
}

private struct FerroIrProgressMolecule: View {
    @Environment(\.ferroTheme) private var theme
    let node: FerroProgressNode

    var body: some View {
        if node.style == "radial" {
            radialBody
        } else {
            linearBody
        }
    }

    private var linearBody: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                if !node.label.isEmpty {
                    Text(node.label)
                        .font(theme.bodyFont(12, weight: .semibold))
                        .foregroundStyle(theme.textPrimary)
                }
                Spacer(minLength: 4)
                Text("\(node.percent)%")
                    .font(theme.numericFont(11.5, weight: .semibold))
                    .foregroundStyle(theme.textSecondary)
                    .monospacedDigit()
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(theme.isDark ? theme.canvas : theme.elevated)
                        .overlay(
                            Capsule().strokeBorder(
                                theme.isHighContrast ? theme.borderStrong : (theme.isDark ? theme.borderSubtle : theme.borderStrong.opacity(0.60)),
                                lineWidth: theme.isHighContrast ? 1.25 : 1
                            )
                        )
                    Capsule()
                        .fill(theme.accent)
                        .frame(width: max(node.fraction > 0 ? 6 : 0, geo.size.width * CGFloat(node.fraction)))
                }
            }
            .frame(height: 7)
            if !node.detail.isEmpty {
                Text(node.detail)
                    .font(theme.bodyFont(11.5))
                    .foregroundStyle(theme.textMuted)
            }
        }
    }

    private var radialBody: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(theme.borderSubtle, lineWidth: 10)
                Circle()
                    .trim(from: 0, to: CGFloat(max(0.0, min(1.0, node.fraction))))
                    .stroke(
                        theme.accent,
                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 2) {
                    Text("\(node.percent)%")
                        .font(theme.numericFont(20, weight: .bold))
                        .foregroundStyle(theme.textPrimary)
                        .monospacedDigit()
                    if !node.label.isEmpty {
                        Text(node.label)
                            .font(theme.bodyFont(11, weight: .medium))
                            .foregroundStyle(theme.textSecondary)
                            .lineLimit(1)
                    }
                }
            }
            .frame(width: 112, height: 112)
            if !node.detail.isEmpty {
                Text(node.detail)
                    .font(theme.monoFont(11))
                    .foregroundStyle(theme.textMuted)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: theme.radiusMd, style: .continuous)
                .fill(theme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: theme.radiusMd, style: .continuous)
                .strokeBorder(theme.panelBorder, lineWidth: 1)
        )
    }
}

private struct FerroIrMetricCardMolecule: View {
    @Environment(\.ferroTheme) private var theme
    let node: FerroMetricCardNode

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(node.label)
                .font(theme.bodyFont(11.5, weight: .medium))
                .foregroundStyle(theme.textSecondary)
            Text(node.value)
                .font(theme.numericFont(22, weight: .bold))
                .foregroundStyle(theme.textPrimary)
                .monospacedDigit()
            if !node.detail.isEmpty {
                Text(node.detail)
                    .font(theme.bodyFont(11.5))
                    .foregroundStyle(theme.textMuted)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: theme.radiusMd, style: .continuous)
                .fill(theme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: theme.radiusMd, style: .continuous)
                .strokeBorder(theme.panelBorder, lineWidth: 1)
        )
    }
}

private struct FerroIrListRowMolecule: View {
    @Environment(\.ferroTheme) private var theme
    let node: FerroListRowNode
    let onAction: (FerroIrAction) -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(node.title)
                    .font(theme.monoFont(12.5, weight: .semibold))
                    .foregroundStyle(theme.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.middle)
                if !node.subtitle.isEmpty {
                    Text(node.subtitle)
                        .font(theme.bodyFont(11.5))
                        .foregroundStyle(theme.textSecondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 8)
            HStack(spacing: 6) {
                ForEach(Array(node.badges.prefix(2).enumerated()), id: \.offset) { _, badge in
                    FerroIrBadgeAtom(node: badge)
                }
                ForEach(node.actions) { action in
                    FerroIrButtonAtom(node: action, onAction: onAction)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
    }
}

private struct FerroIrStatusBannerMolecule: View {
    @Environment(\.ferroTheme) private var theme
    let node: FerroStatusBannerNode

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: iconName)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(toneColor)
            Text(node.message)
                .font(theme.bodyFont(12.5, weight: .medium))
                .foregroundStyle(theme.textPrimary)
            Spacer(minLength: 4)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: theme.radiusSm, style: .continuous)
                .fill(toneColor.opacity(0.12))
        )
        .overlay(
            RoundedRectangle(cornerRadius: theme.radiusSm, style: .continuous)
                .strokeBorder(toneColor.opacity(0.45), lineWidth: 1)
        )
    }

    private var toneColor: Color {
        switch node.tone {
        case "success": return theme.success
        case "warning": return theme.warning
        case "danger": return theme.danger
        default: return theme.accent
        }
    }

    private var iconName: String {
        switch node.tone {
        case "success": return "checkmark.circle.fill"
        case "warning": return "exclamationmark.triangle.fill"
        case "danger": return "xmark.octagon.fill"
        default: return "info.circle.fill"
        }
    }
}

// MARK: - Organisms

private struct FerroIrDataTableOrganism: View {
    @Environment(\.ferroTheme) private var theme
    let node: FerroDataTableNode
    let onAction: (FerroIrAction) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !node.columns.isEmpty {
                HStack(spacing: 12) {
                    ForEach(Array(node.columns.enumerated()), id: \.offset) { idx, col in
                        Text(col)
                            .font(theme.bodyFont(11, weight: .semibold))
                            .foregroundStyle(theme.textMuted)
                            .frame(maxWidth: idx == 0 ? .infinity : nil, alignment: .leading)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(theme.elevated)
                Rectangle()
                    .fill(theme.borderSubtle)
                    .frame(height: 1)
            }
            ForEach(Array(node.rows.enumerated()), id: \.element.id) { idx, row in
                FerroIrListRowMolecule(node: row, onAction: onAction)
                if idx + 1 < node.rows.count {
                    Rectangle()
                        .fill(theme.borderSubtle)
                        .frame(height: 1)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: theme.radiusMd, style: .continuous)
                .fill(theme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: theme.radiusMd, style: .continuous)
                .strokeBorder(theme.panelBorder, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: theme.radiusMd, style: .continuous))
    }
}

private struct FerroIrStackOrganism: View {
    let node: FerroStackNode
    let onAction: (FerroIrAction) -> Void
    let customRenderer: ((FerroCustomNode) -> AnyView?)?

    var body: some View {
        if node.horizontal {
            HStack(alignment: .center, spacing: node.gap) {
                ForEach(Array(node.children.enumerated()), id: \.offset) { _, child in
                    FerroIrView(node: child, onAction: onAction, customRenderer: customRenderer)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: node.gap) {
                ForEach(Array(node.children.enumerated()), id: \.offset) { _, child in
                    FerroIrView(node: child, onAction: onAction, customRenderer: customRenderer)
                }
            }
        }
    }
}

private struct FerroIrToolbarOrganism: View {
    @Environment(\.ferroTheme) private var theme
    let node: FerroToolbarNode
    let onAction: (FerroIrAction) -> Void
    let customRenderer: ((FerroCustomNode) -> AnyView?)?

    var body: some View {
        HStack(spacing: theme.spaceSm) {
            ForEach(Array(node.items.enumerated()), id: \.offset) { _, item in
                FerroIrView(node: item, onAction: onAction, customRenderer: customRenderer)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, theme.spaceLg)
        .padding(.vertical, 9)
        .background(theme.surface)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(theme.borderSubtle)
                .frame(height: 1)
        }
    }
}

private struct FerroIrSidebarNavOrganism: View {
    @Environment(\.ferroTheme) private var theme
    let node: FerroSidebarNavNode
    let onAction: (FerroIrAction) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if !node.title.isEmpty {
                Text(node.title.uppercased())
                    .font(theme.bodyFont(10.5, weight: .semibold))
                    .foregroundStyle(theme.textMuted)
                    .tracking(0.8)
                    .padding(.horizontal, 10)
                    .padding(.bottom, 4)
            }
            ForEach(node.items) { item in
                Button {
                    onAction(.selectNav(id: item.id))
                } label: {
                    HStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                            .fill(item.active ? theme.accent : Color.clear)
                            .frame(width: 3, height: 15)
                        Text(item.label)
                            .font(theme.bodyFont(12.5, weight: item.active ? .semibold : .regular))
                            .foregroundStyle(item.active ? theme.textPrimary : theme.textSecondary)
                        Spacer(minLength: 4)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: theme.radiusSm, style: .continuous)
                            .fill(item.active ? theme.elevated : Color.clear)
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct FerroIrSplitPaneOrganism: View {
    @Environment(\.ferroTheme) private var theme
    let node: FerroSplitPaneNode
    let onAction: (FerroIrAction) -> Void
    let customRenderer: ((FerroCustomNode) -> AnyView?)?

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            if !node.sidebar.isEmpty && node.sidebarWidth > 0 {
                ScrollView {
                    VStack(alignment: .leading, spacing: theme.spaceMd) {
                        ForEach(Array(node.sidebar.enumerated()), id: \.offset) { _, child in
                            FerroIrView(node: child, onAction: onAction, customRenderer: customRenderer)
                        }
                    }
                    .padding(theme.spaceMd)
                }
                .frame(width: node.sidebarWidth)
                .background(theme.surface)
                Rectangle()
                    .fill(theme.borderSubtle)
                    .frame(width: 1)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: theme.spaceMd) {
                    ForEach(Array(node.center.enumerated()), id: \.offset) { _, child in
                        FerroIrView(node: child, onAction: onAction, customRenderer: customRenderer)
                    }
                }
                .padding(theme.spaceLg)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(minWidth: max(480, node.minCenterWidth), maxWidth: .infinity, maxHeight: .infinity)
            .background(theme.canvas)
        }
    }
}

private struct FerroIrInspectorOrganism: View {
    @Environment(\.ferroTheme) private var theme
    let node: FerroInspectorNode
    let onAction: (FerroIrAction) -> Void
    let customRenderer: ((FerroCustomNode) -> AnyView?)?

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spaceSm) {
            if !node.title.isEmpty {
                Text(node.title)
                    .font(theme.bodyFont(12, weight: .semibold))
                    .foregroundStyle(theme.textSecondary)
            }
            ForEach(Array(node.sections.enumerated()), id: \.offset) { _, section in
                FerroIrView(node: section, onAction: onAction, customRenderer: customRenderer)
            }
        }
        .padding(.horizontal, theme.spaceLg)
        .padding(.vertical, theme.spaceMd)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.surface)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(theme.borderSubtle)
                .frame(height: 1)
        }
    }
}

private struct FerroIrCustomFallback: View {
    @Environment(\.ferroTheme) private var theme
    let node: FerroCustomNode

    var body: some View {
        HStack(spacing: 8) {
            Text(node.fallbackText.isEmpty ? node.controlKind : node.fallbackText)
                .font(theme.monoFont(12))
                .foregroundStyle(theme.textSecondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: theme.radiusSm, style: .continuous)
                .fill(theme.elevated)
        )
        .overlay(
            RoundedRectangle(cornerRadius: theme.radiusSm, style: .continuous)
                .strokeBorder(theme.borderSubtle, lineWidth: 1)
        )
    }
}
