import SwiftData
import SwiftUI
import UIKit

struct InspectionStep: View {
    @Bindable var appointment: Appointment
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var activeView: BodySketchView = .front
    @State private var selectedCategory: InspectionPinCategory = .postureAsymmetry
    @State private var selectedPinID: UUID?
    @State private var dragPinID: UUID?

    var body: some View {
        Group {
            if sizeClass == .compact {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        sketchChrome
                        fields
                    }
                    .padding(16)
                }
            } else {
                HStack(alignment: .top, spacing: 20) {
                    sketchChrome
                        .frame(maxWidth: 230)
                        .padding(.leading, 16)
                        .padding(.vertical, 12)
                    ScrollView {
                        fields
                            .padding(.trailing, 16)
                            .padding(.vertical, 12)
                    }
                    .layoutPriority(1)
                    .scrollDismissesKeyboard(.immediately)
                }
            }
        }
        .onChange(of: activeView) { _, view in
            if let id = selectedPinID,
               appointment.inspectionPins.first(where: { $0.id == id })?.view != view {
                selectedPinID = nil
            }
        }
    }

    private var fields: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(visiblePins) { pin in
                pinRow(pin)
            }
            globalFields
        }
    }

    private var sketchChrome: some View {
        VStack(alignment: .leading, spacing: 10) {
            viewPicker
            categoryPicker
            sketchWithEdges
        }
    }

    private var viewPicker: some View {
        HStack(spacing: 0) {
            ForEach(BodySketchView.allCases) { view in
                Button {
                    activeView = view
                } label: {
                    Text(LocalizedStringKey(view.titleKey))
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(activeView == view ? Color.accentColor.opacity(0.18) : Color.clear)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("appointment.inspection.view.\(view.rawValue)")
                .accessibilityAddTraits(activeView == view ? .isSelected : [])
            }
        }
        .background(Color.secondary.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var categoryPicker: some View {
        HStack(spacing: 6) {
            ForEach(InspectionPinCategory.allCases) { category in
                let style = InspectionCategoryRegistry.style(category)
                Button {
                    selectedCategory = category
                    if let id = selectedPinID {
                        updatePin(id: id) { $0.category = category }
                    }
                } label: {
                    Image(systemName: style.symbolName)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(style.color)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(style.color.opacity(selectedCategory == category ? 0.18 : 0.06))
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(selectedCategory == category ? style.color : Color.clear, lineWidth: 2)
                        }
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("appointment.inspection.category.\(category.rawValue)")
                .accessibilityLabel(Text(LocalizedStringKey(style.titleKey)))
                .accessibilityAddTraits(selectedCategory == category ? .isSelected : [])
            }
        }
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
    }

    private func edgeLabel(_ key: LocalizedStringKey) -> some View {
        Text(key)
            .font(.headline.weight(.bold))
            .foregroundStyle(.secondary)
            .frame(width: 18)
            .accessibilityHidden(false)
    }

    private var sketchCanvas: some View {
        GeometryReader { geo in
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.secondary.opacity(0.06))
                BodyOutline(view: activeView)
                    .fill(Color.secondary.opacity(0.1))
                BodyOutline(view: activeView)
                    .stroke(Color.primary.opacity(0.82), lineWidth: 2)
                ForEach(visiblePins) { pin in
                    pinMark(pin)
                        .position(
                            x: CGFloat(pin.x) * geo.size.width,
                            y: CGFloat(pin.y) * geo.size.height
                        )
                        .allowsHitTesting(false)
                }
                SketchHitView(
                    onTap: { point in handleTap(at: point, size: geo.size) },
                    onDrag: { point in
                        if dragPinID == nil {
                            dragPinID = hitPin(at: point, size: geo.size)?.id
                        }
                        if let id = dragPinID {
                            movePin(id: id, to: point, size: geo.size)
                        }
                    },
                    onDragEnd: { dragPinID = nil }
                )
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
        .frame(height: 400)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("appointment.inspection.sketch")
        .accessibilityLabel(Text("appointment.inspection.sketch"))
        .accessibilityValue(Text("\(appointment.inspectionPins.count)"))
    }

    private func handleTap(at point: CGPoint, size: CGSize) {
        if let pin = hitPin(at: point, size: size) {
            selectPin(pin.id)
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
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(style.color)
                .frame(width: 22, height: 22)
                .background(.thinMaterial, in: Circle())
        }
        .accessibilityIdentifier("appointment.inspection.pin.\(pin.id.uuidString)")
        .accessibilityLabel(Text(LocalizedStringKey(style.titleKey)))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func pinRow(_ pin: InspectionPin) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Picker("appointment.inspection.category", selection: categoryBinding(pin.id)) {
                ForEach(InspectionPinCategory.allCases) { category in
                    Text(LocalizedStringKey(InspectionCategoryRegistry.style(category).titleKey)).tag(category)
                }
            }
            .pickerStyle(.menu)
            Text("appointment.inspection.side.label")
                .font(.subheadline.weight(.semibold))
                .accessibilityIdentifier("appointment.inspection.side.label")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)], spacing: 6) {
                ForEach(PatientSide.allCases) { side in
                    Button {
                        updatePin(id: pin.id) { $0.side = side }
                    } label: {
                        Text(LocalizedStringKey(side.titleKey))
                            .font(.caption.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(pin.side == side ? Color.accentColor : Color.secondary)
                    .accessibilityIdentifier("appointment.inspection.side.\(side.rawValue)")
                    .accessibilityAddTraits(pin.side == side ? .isSelected : [])
                }
            }
            if pin.side == nil {
                Text("appointment.inspection.side.required")
                    .font(.caption)
                    .foregroundStyle(.red)
                    .accessibilityIdentifier("appointment.inspection.side.required")
            }
            TextField("appointment.inspection.note", text: noteBinding(pin.id), axis: .vertical)
                .accessibilityIdentifier("appointment.inspection.note")
            Button("appointment.inspection.delete", role: .destructive) {
                deletePin(pin.id)
            }
            .accessibilityIdentifier("appointment.inspection.delete")
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(pin.id == selectedPinID ? Color.accentColor.opacity(0.08) : Color.secondary.opacity(0.06))
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("appointment.inspection.row.\(pin.id.uuidString)")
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
                        .tint(appointment.inspectionDirection == direction ? Color.accentColor : Color.secondary)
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
                        .tint(appointment.postureType == type ? Color.accentColor : Color.secondary)
                        .accessibilityIdentifier("appointment.inspection.posture.\(type.rawValue)")
                        .accessibilityAddTraits(appointment.postureType == type ? .isSelected : [])
                    }
                }
            }
            schoolLabeled("appointment.inspection.breathing") {
                TextField("", text: $appointment.breathing, axis: .vertical)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .accessibilityLabel(Text("appointment.inspection.breathing"))
                    .accessibilityIdentifier("appointment.inspection.breathing")
            }
            schoolLabeled("appointment.inspection.skin") {
                TextField("", text: $appointment.skin, axis: .vertical)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .accessibilityLabel(Text("appointment.inspection.skin"))
                    .accessibilityIdentifier("appointment.inspection.skin")
            }
            TextField("appointment.visual", text: $appointment.visualFindingsNote, axis: .vertical)
                .accessibilityIdentifier("appointment.visual")
        }
    }

    private func schoolLabeled<Content: View>(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline.weight(.semibold))
            Text("appointment.inspection.schoolFlow")
                .font(.caption)
                .foregroundStyle(.secondary)
            content()
        }
    }

    private var visiblePins: [InspectionPin] {
        appointment.inspectionPins.filter { $0.view == activeView }
    }

    private func hitPin(at point: CGPoint, size: CGSize) -> InspectionPin? {
        let threshold: CGFloat = 28
        return visiblePins
            .map { pin -> (InspectionPin, CGFloat) in
                let dx = CGFloat(pin.x) * size.width - point.x
                let dy = CGFloat(pin.y) * size.height - point.y
                return (pin, hypot(dx, dy))
            }
            .filter { $0.1 <= threshold }
            .min { $0.1 < $1.1 }?
            .0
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

    private func movePin(id: UUID, to point: CGPoint, size: CGSize) {
        guard size.width > 0, size.height > 0 else { return }
        updatePin(id: id) { pin in
            pin.x = InspectionGeometry.clamp(Double(point.x / size.width))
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

private struct BodyOutline: Shape {
    var view: BodySketchView

    func path(in rect: CGRect) -> Path {
        var path = Path()
        func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGRect {
            CGRect(
                x: rect.minX + x * rect.width,
                y: rect.minY + y * rect.height,
                width: w * rect.width,
                height: h * rect.height
            )
        }
        func ellipse(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
            path.addEllipse(in: box(x, y, w, h))
        }
        func round(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ radius: CGFloat) {
            let r = radius * min(rect.width, rect.height)
            path.addRoundedRect(in: box(x, y, w, h), cornerSize: CGSize(width: r, height: r))
        }

        switch view {
        case .front, .back:
            ellipse(0.38, 0.03, 0.24, 0.13)
            round(0.46, 0.15, 0.08, 0.045, 0.02)
            round(0.30, 0.185, 0.40, 0.30, 0.07)
            round(0.15, 0.20, 0.14, 0.28, 0.06)
            round(0.71, 0.20, 0.14, 0.28, 0.06)
            ellipse(0.16, 0.46, 0.12, 0.055)
            ellipse(0.72, 0.46, 0.12, 0.055)
            round(0.34, 0.49, 0.13, 0.38, 0.055)
            round(0.53, 0.49, 0.13, 0.38, 0.055)
            ellipse(0.30, 0.855, 0.18, 0.055)
            ellipse(0.52, 0.855, 0.18, 0.055)
            if view == .back {
                round(0.485, 0.22, 0.03, 0.24, 0.015)
            }
        case .side:
            ellipse(0.40, 0.03, 0.18, 0.13)
            ellipse(0.55, 0.075, 0.07, 0.04)
            round(0.44, 0.15, 0.09, 0.045, 0.02)
            round(0.38, 0.19, 0.22, 0.30, 0.06)
            round(0.54, 0.22, 0.09, 0.26, 0.04)
            ellipse(0.56, 0.46, 0.09, 0.05)
            round(0.40, 0.49, 0.14, 0.36, 0.05)
            ellipse(0.46, 0.83, 0.20, 0.055)
        }
        return path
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

private extension InspectionCategoryStyle {
    var color: Color {
        Color(red: red, green: green, blue: blue)
    }
}
