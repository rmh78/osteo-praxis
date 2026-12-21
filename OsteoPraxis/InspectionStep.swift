import SwiftData
import SwiftUI
import UIKit

struct InspectionStep: View {
    @Bindable var appointment: Appointment
    @Environment(\.osteoTheme) private var theme
    @Environment(\.osteoLayoutWidth) private var layoutWidth
    @State private var activeView: BodySketchView = .front
    @State private var selectedCategory: InspectionPinCategory = .postureAsymmetry
    @State private var selectedPinID: UUID?
    @State private var dragPinID: UUID?
    @State private var dragMarkRole: InspectionSketchMarkRole = .stored
    @State private var pickerBlockHeight: CGFloat = 112

    private var isWide: Bool {
        layoutWidth >= theme.wideBreakpoint
    }

    var body: some View {
        Group {
            if isWide {
                GeometryReader { geo in
                    HStack(alignment: .top, spacing: theme.spacing.sm) {
                        OsteoCard(fillsHeight: true) {
                            sketchChrome(availableHeight: geo.size.height - theme.spacing.sm * 2)
                        }
                        .frame(maxWidth: 420, maxHeight: .infinity, alignment: .top)
                        .frame(height: geo.size.height, alignment: .top)
                        ScrollView {
                            fields
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                        .scrollDismissesKeyboard(.immediately)
                    }
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
                }
                .padding(theme.spacing.sm)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: theme.spacing.sm) {
                        OsteoCard {
                            sketchChrome
                        }
                        fields
                    }
                    .padding(theme.spacing.sm)
                }
            }
        }
        .background(Color.osteoCanvas)
        .onChange(of: activeView) { _, view in
            if let id = selectedPinID,
               appointment.inspectionPins.first(where: { $0.id == id })?.view != view {
                selectedPinID = nil
            }
        }
    }

    private var fields: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            if isWide {
                OsteoCard {
                    categoryPicker
                }
            }
            ForEach(visiblePins) { pin in
                OsteoCard {
                    pinRow(pin)
                }
            }
            OsteoCard {
                globalFields
            }
        }
    }

    private var sketchChrome: some View {
        sketchChrome(availableHeight: nil)
    }

    private func sketchChrome(availableHeight: CGFloat?) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            pickerBlock
            if let availableHeight {
                sketchWithEdges
                    .frame(height: wideSketchHeight(in: availableHeight), alignment: .top)
            } else {
                sketchWithEdges
            }
        }
        .frame(maxWidth: .infinity, maxHeight: availableHeight == nil ? nil : .infinity, alignment: .top)
    }

    private var pickerBlock: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            figurePicker
            viewPicker
            if !isWide {
                categoryPicker
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.height
        } action: { height in
            pickerBlockHeight = height
        }
    }

    private func wideSketchHeight(in total: CGFloat) -> CGFloat {
        min(BodySketchCanvas.height, max(280, total - pickerBlockHeight - theme.spacing.sm))
    }

    private var figurePicker: some View {
        OsteoSegmentedControl(
            options: InspectionBodyFigure.allCases,
            selection: figureBinding,
            title: { LocalizedStringKey($0.titleKey) },
            identifier: { "appointment.inspection.figure.\($0.rawValue)" }
        )
    }

    private var viewPicker: some View {
        OsteoSegmentedControl(
            options: BodySketchView.allCases,
            selection: $activeView,
            title: { LocalizedStringKey($0.titleKey) },
            identifier: { "appointment.inspection.view.\($0.rawValue)" }
        )
    }

    private var figureBinding: Binding<InspectionBodyFigure> {
        Binding(
            get: { appointment.inspectionFigure },
            set: { appointment.inspectionFigure = $0 }
        )
    }

    private var categoryPicker: some View {
        LazyVGrid(columns: categoryColumns, spacing: 8) {
            ForEach(InspectionPinCategory.allCases) { category in
                let style = InspectionCategoryRegistry.style(category)
                let selected = selectedCategory == category
                Button {
                    selectedCategory = category
                    if let id = selectedPinID {
                        updatePin(id: id) { $0.category = category }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: style.symbolName)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(style.color)
                            .frame(width: 16)
                        Text(LocalizedStringKey(style.titleKey))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.osteoTextPrimary)
                            .lineLimit(3)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, 8)
                    .frame(minHeight: 44)
                    .background(
                        RoundedRectangle(cornerRadius: theme.radius.control, style: .continuous)
                            .fill(selected ? Color.osteoAccentSoft : Color.osteoSubtle)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: theme.radius.control, style: .continuous)
                            .stroke(selected ? Color.osteoAccent : Color.osteoHairline, lineWidth: selected ? 2 : 1)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("appointment.inspection.category.\(category.rawValue)")
                .accessibilityLabel(Text(LocalizedStringKey(style.titleKey)))
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .accessibilityIdentifier("appointment.inspection.categories")
    }

    private var categoryColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 8), count: 2)
    }

    private var sketchWithEdges: some View {
        HStack(spacing: 4) {
            if activeView != .side {
                edgeLabel(activeView == .front ? "appointment.inspection.edge.r" : "appointment.inspection.edge.l")
                    .accessibilityIdentifier(activeView == .front ? "appointment.inspection.edge.r" : "appointment.inspection.edge.l")
            }
            sketchCanvas
            if activeView != .side {
                edgeLabel(activeView == .front ? "appointment.inspection.edge.l" : "appointment.inspection.edge.r")
                    .accessibilityIdentifier(activeView == .front ? "appointment.inspection.edge.l" : "appointment.inspection.edge.r")
            }
        }
        .frame(maxWidth: .infinity, alignment: .top)
    }

    private func edgeLabel(_ key: LocalizedStringKey) -> some View {
        Text(key)
            .font(.headline.weight(.bold))
            .foregroundStyle(Color.osteoTextSecondary)
            .frame(width: 18)
            .accessibilityHidden(false)
    }

    private var sketchCanvas: some View {
        Color.clear
            .aspectRatio(BodySketchCanvas.aspect, contentMode: .fit)
            .overlay {
                GeometryReader { geo in
                    sketchContents(in: geo.size)
                }
            }
            .frame(
                maxWidth: BodySketchCanvas.width,
                maxHeight: BodySketchCanvas.height
            )
            .contentShape(Rectangle())
            .background {
                Color.clear
                    .accessibilityElement()
                    .accessibilityIdentifier("appointment.inspection.sketch")
                    .accessibilityLabel(Text("appointment.inspection.sketch"))
                    .accessibilityValue(Text("\(appointment.inspectionPins.count)"))
            }
    }

    private func sketchContents(in size: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.osteoSubtle)
                .frame(width: size.width, height: size.height)
            Image(appointment.inspectionFigure.assetName(for: activeView))
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .foregroundStyle(Color.osteoTextPrimary)
                .frame(width: size.width, height: size.height)
                .accessibilityHidden(true)
            SketchHitView(
                onTap: { point in handleTap(at: point, size: size) },
                onDrag: { point in
                    if dragPinID == nil, let hit = hitMark(at: point, size: size) {
                        dragPinID = hit.pin.id
                        dragMarkRole = hit.mark.role
                    }
                    if let id = dragPinID {
                        movePin(id: id, role: dragMarkRole, to: point, size: size)
                    }
                },
                onDragEnd: {
                    dragPinID = nil
                    dragMarkRole = .stored
                }
            )
            .frame(width: size.width, height: size.height)
            .accessibilityHidden(true)
            ForEach(visiblePins) { pin in
                ForEach(InspectionGeometry.marks(for: pin)) { mark in
                    let style = InspectionCategoryRegistry.style(pin.category)
                    pinMark(pin)
                        .frame(width: 30, height: 30)
                        .overlay {
                            InspectionAccessibilityTarget(
                                identifier: "appointment.inspection.pin.\(pin.id.uuidString).\(mark.role.rawValue)",
                                label: Bundle.main.localizedString(forKey: style.titleKey, value: nil, table: nil),
                                selected: pin.id == selectedPinID
                            )
                        }
                        .offset(
                            x: CGFloat(mark.x) * size.width - 15,
                            y: CGFloat(mark.y) * size.height - 15
                        )
                        .allowsHitTesting(false)
                }
                if InspectionGeometry.showsPairedBadge(for: pin),
                   let stored = InspectionGeometry.marks(for: pin).first(where: { $0.role == .stored }) {
                    pairedBadge(pin)
                        .overlay {
                            InspectionAccessibilityTarget(
                                identifier: "appointment.inspection.pin.\(pin.id.uuidString).badge",
                                label: Bundle.main.localizedString(
                                    forKey: "appointment.inspection.side.bilateral",
                                    value: nil,
                                    table: nil
                                ),
                                selected: false
                            )
                        }
                        .offset(
                            x: CGFloat(stored.x) * size.width + 7,
                            y: CGFloat(stored.y) * size.height - 22
                        )
                        .allowsHitTesting(false)
                }
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    private func handleTap(at point: CGPoint, size: CGSize) {
        if let hit = hitMark(at: point, size: size) {
            selectPin(hit.pin.id)
        } else {
            placePin(at: point, size: size)
        }
    }

    private func pinMark(_ pin: InspectionPin) -> some View {
        let style = InspectionCategoryRegistry.style(pin.category)
        let selected = pin.id == selectedPinID
        return ZStack {
            if selected {
                Circle()
                    .stroke(style.color, lineWidth: 3)
                    .frame(width: 30, height: 30)
            }
            Image(systemName: style.symbolName)
                .font(.caption.weight(.bold))
                .foregroundStyle(style.color)
                .frame(width: 22, height: 22)
                .background(Color.osteoCard, in: Circle())
        }
    }

    private func pairedBadge(_ pin: InspectionPin) -> some View {
        let style = InspectionCategoryRegistry.style(pin.category)
        return ZStack {
            Image(systemName: style.symbolName)
                .offset(x: -4)
            Image(systemName: style.symbolName)
                .offset(x: 4)
        }
        .font(.caption2.weight(.bold))
        .foregroundStyle(style.color)
        .frame(width: 22, height: 16)
        .background(Color.osteoCard, in: Capsule())
    }

    private func pinRow(_ pin: InspectionPin) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            pinEditorRow(pin)
            if pin.side == nil {
                Text("appointment.inspection.side.required")
                    .font(.caption)
                    .foregroundStyle(Color.osteoDestructive)
                    .accessibilityIdentifier("appointment.inspection.side.required")
            }
            OsteoTextField(
                title: "appointment.inspection.note",
                text: noteBinding(pin.id),
                axis: .vertical,
                identifier: "appointment.inspection.note"
            )
            Button("appointment.inspection.delete", role: .destructive) {
                deletePin(pin.id)
            }
            .frame(minHeight: 44)
            .accessibilityIdentifier("appointment.inspection.delete")
        }
        .overlay {
            if pin.id == selectedPinID {
                RoundedRectangle(cornerRadius: theme.radius.card, style: .continuous)
                    .stroke(Color.osteoAccent, lineWidth: 2)
                    .padding(-theme.spacing.sm)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("appointment.inspection.row.\(pin.id.uuidString)")
    }

    private func pinEditorRow(_ pin: InspectionPin) -> some View {
        ViewThatFits(in: .horizontal) {
            pinEditorControls(pin, font: .subheadline, horizontalPadding: 8)
            pinEditorControls(pin, font: .caption, horizontalPadding: 6)
            pinEditorControls(pin, font: .caption2, horizontalPadding: 4)
            ScrollView(.horizontal, showsIndicators: false) {
                pinEditorControls(pin, font: .caption2, horizontalPadding: 4)
            }
        }
        .background {
            Color.primary.opacity(0.001)
                .accessibilityElement()
                .accessibilityIdentifier("appointment.inspection.editor.\(pin.id.uuidString)")
                .allowsHitTesting(false)
        }
    }

    private func pinEditorControls(_ pin: InspectionPin, font: Font, horizontalPadding: CGFloat) -> some View {
        HStack(spacing: 4) {
            HStack(spacing: 0) {
                Picker("appointment.inspection.category", selection: categoryBinding(pin.id)) {
                    ForEach(InspectionPinCategory.allCases) { category in
                        Text(LocalizedStringKey(InspectionCategoryRegistry.style(category).titleKey)).tag(category)
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
                .font(font)
                .controlSize(.small)
                .fixedSize(horizontal: true, vertical: false)
            }
            .accessibilityIdentifier("appointment.inspection.category.menu")

            HStack(spacing: 4) {
                ForEach(PatientSide.editorCases) { side in
                    Button {
                        updatePin(id: pin.id) { $0.side = side }
                    } label: {
                        Text(LocalizedStringKey(side.titleKey))
                            .font(font.weight(.semibold))
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                            .padding(.horizontal, horizontalPadding)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 7, style: .continuous)
                                    .fill(pin.side == side ? Color.osteoAccentSoft : Color.osteoSubtle)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("appointment.inspection.side.\(side.rawValue)")
                    .accessibilityAddTraits(pin.side == side ? .isSelected : [])
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel(Text("appointment.inspection.side.label"))
            .accessibilityIdentifier("appointment.inspection.side.label")
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    private var globalFields: some View {
        VStack(alignment: .leading, spacing: 12) {
            schoolLabeled("appointment.inspection.direction") {
                HStack(spacing: 8) {
                    ForEach(InspectionDirection.allCases) { direction in
                        Button {
                            appointment.inspectionDirection = direction
                        } label: {
                            Text(LocalizedStringKey(direction.titleKey))
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .tint(appointment.inspectionDirection == direction ? Color.osteoAccent : Color.osteoTextSecondary)
                        .frame(minHeight: 44)
                        .accessibilityIdentifier("appointment.inspection.direction.\(direction.rawValue)")
                        .accessibilityAddTraits(appointment.inspectionDirection == direction ? .isSelected : [])
                    }
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("appointment.inspection.posture")
                    .font(.subheadline.weight(.semibold))
                HStack(spacing: 8) {
                    ForEach(PostureType.allCases) { type in
                        Button {
                            if appointment.postureType == type {
                                appointment.postureType = nil
                            } else {
                                appointment.postureType = type
                            }
                        } label: {
                            Text(LocalizedStringKey(type.titleKey))
                                .font(.caption.weight(.semibold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .tint(appointment.postureType == type ? Color.osteoAccent : Color.osteoTextSecondary)
                        .frame(minHeight: 44)
                        .accessibilityIdentifier("appointment.inspection.posture.\(type.rawValue)")
                        .accessibilityAddTraits(appointment.postureType == type ? .isSelected : [])
                    }
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("appointment.inspection.schoolFlow")
                    .font(.caption)
                    .foregroundStyle(Color.osteoTextSecondary)
                OsteoTextField(
                    title: "appointment.inspection.breathing",
                    text: $appointment.breathing,
                    axis: .vertical,
                    identifier: "appointment.inspection.breathing"
                )
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("appointment.inspection.schoolFlow")
                    .font(.caption)
                    .foregroundStyle(Color.osteoTextSecondary)
                OsteoTextField(
                    title: "appointment.inspection.skin",
                    text: $appointment.skin,
                    axis: .vertical,
                    identifier: "appointment.inspection.skin"
                )
            }
            OsteoTextField(
                title: "appointment.visual",
                text: $appointment.visualFindingsNote,
                axis: .vertical,
                identifier: "appointment.visual"
            )
        }
    }

    private func schoolLabeled<Content: View>(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline.weight(.semibold))
            Text("appointment.inspection.schoolFlow")
                .font(.caption)
                .foregroundStyle(Color.osteoTextSecondary)
            content()
        }
    }

    private var visiblePins: [InspectionPin] {
        appointment.inspectionPins.filter { $0.view == activeView }
    }

    private func hitMark(at point: CGPoint, size: CGSize) -> (pin: InspectionPin, mark: InspectionSketchMark)? {
        let threshold: CGFloat = 28
        return visiblePins
            .flatMap { pin in InspectionGeometry.marks(for: pin).map { (pin, $0) } }
            .map { pin, mark -> (InspectionPin, InspectionSketchMark, CGFloat) in
                let dx = CGFloat(mark.x) * size.width - point.x
                let dy = CGFloat(mark.y) * size.height - point.y
                return (pin, mark, hypot(dx, dy))
            }
            .filter { $0.2 <= threshold }
            .min { $0.2 < $1.2 }
            .map { ($0.0, $0.1) }
    }

    private func placePin(at point: CGPoint, size: CGSize) {
        guard size.width > 0, size.height > 0 else { return }
        let pin = InspectionGeometry.place(
            view: activeView,
            x: Double(point.x / size.width),
            y: Double(point.y / size.height),
            category: selectedCategory,
            id: UUID()
        )
        var pins = appointment.inspectionPins
        pins.append(pin)
        appointment.inspectionPins = pins
        appointment.updatedAt = Date()
        selectPin(pin.id)
    }

    private func movePin(id: UUID, role: InspectionSketchMarkRole, to point: CGPoint, size: CGSize) {
        guard size.width > 0, size.height > 0 else { return }
        updatePin(id: id) { pin in
            pin.x = InspectionGeometry.storedX(forDrag: Double(point.x / size.width), role: role)
            pin.y = InspectionGeometry.clamp(Double(point.y / size.height))
        }
    }

    private func selectPin(_ id: UUID) {
        selectedPinID = id
        if let category = appointment.inspectionPins.first(where: { $0.id == id })?.category {
            selectedCategory = category
        }
    }

    private func updatePin(id: UUID, mutate: (inout InspectionPin) -> Void) {
        var pins = appointment.inspectionPins
        guard let index = pins.firstIndex(where: { $0.id == id }) else { return }
        mutate(&pins[index])
        appointment.inspectionPins = pins
        appointment.updatedAt = Date()
    }

    private func deletePin(_ id: UUID) {
        var pins = appointment.inspectionPins
        pins.removeAll { $0.id == id }
        appointment.inspectionPins = pins
        appointment.updatedAt = Date()
        if selectedPinID == id {
            selectedPinID = nil
        }
    }

    private func categoryBinding(_ id: UUID) -> Binding<InspectionPinCategory> {
        Binding(
            get: { appointment.inspectionPins.first { $0.id == id }?.category ?? .postureAsymmetry },
            set: { value in
                updatePin(id: id) { $0.category = value }
                if selectedPinID == id {
                    selectedCategory = value
                }
            }
        )
    }

    private func noteBinding(_ id: UUID) -> Binding<String> {
        Binding(
            get: { appointment.inspectionPins.first { $0.id == id }?.note ?? "" },
            set: { value in updatePin(id: id) { $0.note = value } }
        )
    }
}

private enum BodySketchCanvas {
    static let height: CGFloat = 540
    static let aspect: CGFloat = 310 / 814
    static let width: CGFloat = height * aspect
}

private struct InspectionAccessibilityTarget: UIViewRepresentable {
    var identifier: String
    var label: String
    var selected: Bool

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isAccessibilityElement = true
        view.backgroundColor = .clear
        return view
    }

    func updateUIView(_ view: UIView, context: Context) {
        view.accessibilityIdentifier = identifier
        view.accessibilityLabel = label
        view.accessibilityTraits = selected ? [.button, .selected] : .button
    }
}

private struct SketchHitView: UIViewRepresentable {
    var onTap: (CGPoint) -> Void
    var onDrag: (CGPoint) -> Void
    var onDragEnd: () -> Void

    func makeUIView(context: Context) -> SketchHitUIView {
        let view = SketchHitUIView()
        view.onTap = onTap
        view.onDrag = onDrag
        view.onDragEnd = onDragEnd
        return view
    }

    func updateUIView(_ uiView: SketchHitUIView, context: Context) {
        uiView.onTap = onTap
        uiView.onDrag = onDrag
        uiView.onDragEnd = onDragEnd
    }
}

private final class SketchHitUIView: UIControl {
    var onTap: ((CGPoint) -> Void)?
    var onDrag: ((CGPoint) -> Void)?
    var onDragEnd: (() -> Void)?
    private var start = CGPoint.zero
    private var moved = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor.white.withAlphaComponent(0.01)
        isUserInteractionEnabled = true
        isMultipleTouchEnabled = false
        isAccessibilityElement = false
        accessibilityElementsHidden = true
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        autoresizingMask = [.flexibleWidth, .flexibleHeight]
        if let superview {
            frame = superview.bounds
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        if bounds.width < 1, let superview, superview.bounds.width > 1 {
            frame = superview.bounds
        }
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        bounds.contains(point)
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        bounds.contains(point) ? self : nil
    }

    override func accessibilityActivate() -> Bool {
        let point = convert(accessibilityActivationPoint, from: nil)
        onTap?(bounds.contains(point) ? point : CGPoint(x: bounds.width * 0.25, y: bounds.height * 0.4))
        return true
    }

    override func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        start = touch.location(in: self)
        moved = false
        return true
    }

    override func continueTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        let point = touch.location(in: self)
        if hypot(point.x - start.x, point.y - start.y) > 8 {
            moved = true
            onDrag?(point)
        }
        return true
    }

    override func endTracking(_ touch: UITouch?, with event: UIEvent?) {
        if moved {
            onDragEnd?()
        } else {
            onTap?(touch?.location(in: self) ?? start)
        }
    }

    override func cancelTracking(with event: UIEvent?) {
        if moved { onDragEnd?() }
    }
}
