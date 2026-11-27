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
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Spacer(minLength: 0)
                        viewPicker.frame(maxWidth: 380)
                        Spacer(minLength: 0)
                    }
                    categoryPicker
                    HStack(alignment: .top, spacing: 20) {
                        sketchWithEdges
                        ScrollView {
                            fields
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .scrollDismissesKeyboard(.immediately)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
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
            ForEach(Array(BodySketchView.allCases.enumerated()), id: \.element.id) { index, view in
                if index > 0 {
                    Rectangle()
                        .fill(Color.secondary.opacity(0.35))
                        .frame(width: 1, height: 18)
                }
                Button {
                    activeView = view
                } label: {
                    Text(LocalizedStringKey(view.titleKey))
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(activeView == view ? Color.accentColor.opacity(0.22) : Color.clear)
                                .padding(3)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("appointment.inspection.view.\(view.rawValue)")
                .accessibilityAddTraits(activeView == view ? .isSelected : [])
            }
        }
        .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color.secondary.opacity(0.28), lineWidth: 1)
        }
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
                            .foregroundStyle(.primary)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(style.color.opacity(selected ? 0.18 : 0.07))
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(selected ? style.color : Color.secondary.opacity(0.28), lineWidth: selected ? 2 : 1)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("appointment.inspection.category.\(category.rawValue)")
                .accessibilityLabel(Text(LocalizedStringKey(style.titleKey)))
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }

    private var categoryColumns: [GridItem] {
        let count = sizeClass == .compact ? 2 : 3
        return Array(repeating: GridItem(.flexible(), spacing: 8), count: count)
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
                    .stroke(Color.primary.opacity(0.82), style: StrokeStyle(lineWidth: 2, lineJoin: .round))
                if activeView == .back {
                    BackMarks()
                        .stroke(Color.primary.opacity(0.45), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                }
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
        .frame(width: 320, height: 500)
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
        switch view {
        case .front, .back:
            return BodyFigure.smoothClosed(BodyFigure.front, in: BodyFigure.box(in: rect, aspect: 0.62))
        case .side:
            let box = BodyFigure.box(in: rect, aspect: 0.48)
            var path = BodyFigure.smoothClosed(BodyFigure.side, in: box)
            path.addPath(BodyFigure.smoothClosed(BodyFigure.sideArm, in: box))
            return path
        }
    }
}

private struct BackMarks: Shape {
    func path(in rect: CGRect) -> Path {
        let box = BodyFigure.box(in: rect, aspect: 0.62)
        var path = Path()
        path.move(to: BodyFigure.point(0.50, 0.18, in: box))
        path.addQuadCurve(
            to: BodyFigure.point(0.50, 0.49, in: box),
            control: BodyFigure.point(0.485, 0.33, in: box)
        )
        path.move(to: BodyFigure.point(0.42, 0.24, in: box))
        path.addQuadCurve(
            to: BodyFigure.point(0.40, 0.35, in: box),
            control: BodyFigure.point(0.35, 0.28, in: box)
        )
        path.move(to: BodyFigure.point(0.58, 0.24, in: box))
        path.addQuadCurve(
            to: BodyFigure.point(0.60, 0.35, in: box),
            control: BodyFigure.point(0.65, 0.28, in: box)
        )
        return path
    }
}

private enum BodyFigure {
    static let front: [CGPoint] = [
        CGPoint(x: 0.50, y: 0.02),
        CGPoint(x: 0.56, y: 0.04),
        CGPoint(x: 0.59, y: 0.08),
        CGPoint(x: 0.565, y: 0.12),
        CGPoint(x: 0.53, y: 0.138),
        CGPoint(x: 0.55, y: 0.165),
        CGPoint(x: 0.66, y: 0.195),
        CGPoint(x: 0.78, y: 0.22),
        CGPoint(x: 0.83, y: 0.28),
        CGPoint(x: 0.845, y: 0.38),
        CGPoint(x: 0.83, y: 0.48),
        CGPoint(x: 0.80, y: 0.53),
        CGPoint(x: 0.75, y: 0.545),
        CGPoint(x: 0.74, y: 0.50),
        CGPoint(x: 0.755, y: 0.40),
        CGPoint(x: 0.72, y: 0.30),
        CGPoint(x: 0.66, y: 0.27),
        CGPoint(x: 0.62, y: 0.34),
        CGPoint(x: 0.59, y: 0.42),
        CGPoint(x: 0.66, y: 0.51),
        CGPoint(x: 0.64, y: 0.66),
        CGPoint(x: 0.62, y: 0.80),
        CGPoint(x: 0.61, y: 0.91),
        CGPoint(x: 0.68, y: 0.965),
        CGPoint(x: 0.55, y: 0.978),
        CGPoint(x: 0.55, y: 0.92),
        CGPoint(x: 0.56, y: 0.78),
        CGPoint(x: 0.54, y: 0.62),
        CGPoint(x: 0.515, y: 0.525),
        CGPoint(x: 0.485, y: 0.525),
        CGPoint(x: 0.46, y: 0.62),
        CGPoint(x: 0.44, y: 0.78),
        CGPoint(x: 0.45, y: 0.92),
        CGPoint(x: 0.45, y: 0.978),
        CGPoint(x: 0.32, y: 0.965),
        CGPoint(x: 0.39, y: 0.91),
        CGPoint(x: 0.38, y: 0.80),
        CGPoint(x: 0.36, y: 0.66),
        CGPoint(x: 0.34, y: 0.51),
        CGPoint(x: 0.41, y: 0.42),
        CGPoint(x: 0.38, y: 0.34),
        CGPoint(x: 0.34, y: 0.27),
        CGPoint(x: 0.28, y: 0.30),
        CGPoint(x: 0.245, y: 0.40),
        CGPoint(x: 0.26, y: 0.50),
        CGPoint(x: 0.25, y: 0.545),
        CGPoint(x: 0.20, y: 0.53),
        CGPoint(x: 0.17, y: 0.48),
        CGPoint(x: 0.155, y: 0.38),
        CGPoint(x: 0.17, y: 0.28),
        CGPoint(x: 0.22, y: 0.22),
        CGPoint(x: 0.34, y: 0.195),
        CGPoint(x: 0.45, y: 0.165),
        CGPoint(x: 0.47, y: 0.138),
        CGPoint(x: 0.435, y: 0.12),
        CGPoint(x: 0.41, y: 0.08),
        CGPoint(x: 0.44, y: 0.04)
    ]

    static let side: [CGPoint] = [
        CGPoint(x: 0.48, y: 0.02),
        CGPoint(x: 0.56, y: 0.045),
        CGPoint(x: 0.60, y: 0.075),
        CGPoint(x: 0.64, y: 0.10),
        CGPoint(x: 0.56, y: 0.115),
        CGPoint(x: 0.58, y: 0.132),
        CGPoint(x: 0.52, y: 0.15),
        CGPoint(x: 0.49, y: 0.175),
        CGPoint(x: 0.54, y: 0.21),
        CGPoint(x: 0.62, y: 0.30),
        CGPoint(x: 0.58, y: 0.40),
        CGPoint(x: 0.56, y: 0.50),
        CGPoint(x: 0.55, y: 0.62),
        CGPoint(x: 0.57, y: 0.76),
        CGPoint(x: 0.54, y: 0.90),
        CGPoint(x: 0.66, y: 0.965),
        CGPoint(x: 0.42, y: 0.982),
        CGPoint(x: 0.40, y: 0.93),
        CGPoint(x: 0.44, y: 0.80),
        CGPoint(x: 0.42, y: 0.66),
        CGPoint(x: 0.38, y: 0.54),
        CGPoint(x: 0.33, y: 0.48),
        CGPoint(x: 0.36, y: 0.38),
        CGPoint(x: 0.32, y: 0.28),
        CGPoint(x: 0.35, y: 0.20),
        CGPoint(x: 0.41, y: 0.15),
        CGPoint(x: 0.40, y: 0.07)
    ]

    static let sideArm: [CGPoint] = [
        CGPoint(x: 0.48, y: 0.23),
        CGPoint(x: 0.58, y: 0.29),
        CGPoint(x: 0.60, y: 0.40),
        CGPoint(x: 0.56, y: 0.50),
        CGPoint(x: 0.58, y: 0.555),
        CGPoint(x: 0.50, y: 0.56),
        CGPoint(x: 0.48, y: 0.50),
        CGPoint(x: 0.45, y: 0.40),
        CGPoint(x: 0.42, y: 0.30)
    ]

    static func box(in rect: CGRect, aspect: CGFloat) -> CGRect {
        let width = min(rect.width * 0.94, rect.height * aspect)
        let height = width / aspect
        return CGRect(x: rect.midX - width / 2, y: rect.midY - height / 2, width: width, height: height)
    }

    static func point(_ x: CGFloat, _ y: CGFloat, in box: CGRect) -> CGPoint {
        CGPoint(x: box.minX + x * box.width, y: box.minY + y * box.height)
    }

    static func smoothClosed(_ unit: [CGPoint], in box: CGRect) -> Path {
        let points = unit.map { point($0.x, $0.y, in: box) }
        var path = Path()
        let count = points.count
        guard count > 2 else { return path }
        path.move(to: points[0])
        for index in 0..<count {
            let previous = points[(index - 1 + count) % count]
            let current = points[index]
            let next = points[(index + 1) % count]
            let after = points[(index + 2) % count]
            let control1 = CGPoint(
                x: current.x + (next.x - previous.x) / 6,
                y: current.y + (next.y - previous.y) / 6
            )
            let control2 = CGPoint(
                x: next.x - (after.x - current.x) / 6,
                y: next.y - (after.y - current.y) / 6
            )
            path.addCurve(to: next, control1: control1, control2: control2)
        }
        path.closeSubpath()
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
