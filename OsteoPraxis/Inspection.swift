import Foundation

enum BodySketchView: String, Codable, CaseIterable, Identifiable, Sendable {
    case front
    case back
    case side

    var id: String { rawValue }

    var titleKey: String { "appointment.inspection.view.\(rawValue)" }
}

enum InspectionBodyFigure: String, Codable, CaseIterable, Identifiable, Sendable {
    case female
    case male

    var id: String { rawValue }

    var titleKey: String { "appointment.inspection.figure.\(rawValue)" }

    func assetName(for view: BodySketchView) -> String {
        switch (self, view) {
        case (.female, .front): "BodySketchFemaleFront"
        case (.female, .back): "BodySketchFemaleBack"
        case (.female, .side): "BodySketchFemaleSide"
        case (.male, .front): "BodySketchMaleFront"
        case (.male, .back): "BodySketchMaleBack"
        case (.male, .side): "BodySketchMaleSide"
        }
    }
}

enum InspectionPinCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case postureAsymmetry
    case scar
    case skinChange
    case swellingEdema
    case tissueRelief
    case guardingMovement

    var id: String { rawValue }

    var style: InspectionCategoryStyle { InspectionCategoryRegistry.style(self) }
}

enum PatientSide: String, Codable, CaseIterable, Identifiable, Sendable {
    case left
    case right
    case bilateral
    case midline

    var id: String { rawValue }

    var titleKey: String { "appointment.inspection.side.\(rawValue)" }

    static let editorCases: [PatientSide] = [.left, .right, .midline, .bilateral]
}

enum InspectionDirection: String, Codable, CaseIterable, Identifiable, Sendable {
    case feetToHead
    case headToFeet

    var id: String { rawValue }

    var titleKey: String { "appointment.inspection.direction.\(rawValue)" }
}

enum PostureType: String, Codable, CaseIterable, Identifiable, Sendable {
    case unremarkable
    case anterior
    case posterior

    var id: String { rawValue }

    var titleKey: String { "appointment.inspection.posture.\(rawValue)" }
}

struct InspectionCategoryStyle: Equatable, Sendable {
    var titleKey: String
    var symbolName: String
    var red: Double
    var green: Double
    var blue: Double
}

enum InspectionCategoryRegistry {
    static func style(_ category: InspectionPinCategory) -> InspectionCategoryStyle {
        switch category {
        case .postureAsymmetry:
            InspectionCategoryStyle(
                titleKey: "appointment.inspection.category.postureAsymmetry",
                symbolName: "figure.stand",
                red: 0,
                green: 114.0 / 255,
                blue: 178.0 / 255
            )
        case .scar:
            InspectionCategoryStyle(
                titleKey: "appointment.inspection.category.scar",
                symbolName: "bandage.fill",
                red: 230.0 / 255,
                green: 159.0 / 255,
                blue: 0
            )
        case .skinChange:
            InspectionCategoryStyle(
                titleKey: "appointment.inspection.category.skinChange",
                symbolName: "circle.hexagongrid.fill",
                red: 204.0 / 255,
                green: 121.0 / 255,
                blue: 167.0 / 255
            )
        case .swellingEdema:
            InspectionCategoryStyle(
                titleKey: "appointment.inspection.category.swellingEdema",
                symbolName: "drop.fill",
                red: 86.0 / 255,
                green: 180.0 / 255,
                blue: 233.0 / 255
            )
        case .tissueRelief:
            InspectionCategoryStyle(
                titleKey: "appointment.inspection.category.tissueRelief",
                symbolName: "square.stack.3d.up.fill",
                red: 213.0 / 255,
                green: 94.0 / 255,
                blue: 0
            )
        case .guardingMovement:
            InspectionCategoryStyle(
                titleKey: "appointment.inspection.category.guardingMovement",
                symbolName: "figure.walk",
                red: 0,
                green: 158.0 / 255,
                blue: 115.0 / 255
            )
        }
    }
}

struct InspectionPin: Codable, Equatable, Identifiable, Sendable {
    var id: UUID
    var view: BodySketchView
    var x: Double
    var y: Double
    var category: InspectionPinCategory
    var side: PatientSide?
    var note: String

    init(
        id: UUID = UUID(),
        view: BodySketchView,
        x: Double,
        y: Double,
        category: InspectionPinCategory,
        side: PatientSide? = nil,
        note: String = ""
    ) {
        self.id = id
        self.view = view
        self.x = InspectionGeometry.clamp(x)
        self.y = InspectionGeometry.clamp(y)
        self.category = category
        self.side = side
        self.note = note
    }

    private enum CodingKeys: String, CodingKey {
        case id, view, x, y, category, side, note
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(view, forKey: .view)
        try container.encode(x, forKey: .x)
        try container.encode(y, forKey: .y)
        try container.encode(category, forKey: .category)
        try container.encodeIfPresent(side, forKey: .side)
        try container.encode(note, forKey: .note)
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        view = try container.decode(BodySketchView.self, forKey: .view)
        x = InspectionGeometry.clamp(try container.decode(Double.self, forKey: .x))
        y = InspectionGeometry.clamp(try container.decode(Double.self, forKey: .y))
        category = try container.decode(InspectionPinCategory.self, forKey: .category)
        side = try container.decodeIfPresent(PatientSide.self, forKey: .side)
        note = try container.decodeIfPresent(String.self, forKey: .note) ?? ""
    }
}

enum InspectionSketchMarkRole: String, Equatable, Sendable {
    case stored
    case mirror
}

struct InspectionSketchMark: Equatable, Identifiable, Sendable {
    var pinID: UUID
    var x: Double
    var y: Double
    var role: InspectionSketchMarkRole

    var id: String { "\(pinID.uuidString).\(role.rawValue)" }
}

enum InspectionGeometry {
    static func clamp(_ value: Double) -> Double {
        guard value.isFinite else { return 0 }
        return min(1, max(0, value))
    }

    static func marks(for pin: InspectionPin) -> [InspectionSketchMark] {
        let x = clamp(pin.x)
        let y = clamp(pin.y)
        let stored = InspectionSketchMark(pinID: pin.id, x: x, y: y, role: .stored)
        guard pin.side == .bilateral, pin.view == .front || pin.view == .back else {
            return [stored]
        }
        let mirrored = 1 - x
        guard mirrored != x else { return [stored] }
        return [stored, InspectionSketchMark(pinID: pin.id, x: mirrored, y: y, role: .mirror)]
    }

    static func storedX(forDrag dragX: Double, role: InspectionSketchMarkRole) -> Double {
        let clamped = clamp(dragX)
        switch role {
        case .stored:
            return clamped
        case .mirror:
            return 1 - clamped
        }
    }

    static func showsPairedBadge(for pin: InspectionPin) -> Bool {
        guard pin.side == .bilateral else { return false }
        switch pin.view {
        case .side:
            return true
        case .front, .back:
            return clamp(pin.x) == 0.5
        }
    }

    static func suggestedSide(view: BodySketchView, x: Double) -> PatientSide? {
        switch view {
        case .side:
            return nil
        case .front, .back:
            let clamped = clamp(x)
            if clamped < 0.42 {
                return view == .front ? .right : .left
            }
            if clamped > 0.58 {
                return view == .front ? .left : .right
            }
            return .midline
        }
    }

    static func place(
        view: BodySketchView,
        x: Double,
        y: Double,
        category: InspectionPinCategory,
        id: UUID
    ) -> InspectionPin {
        InspectionPin(
            id: id,
            view: view,
            x: x,
            y: y,
            category: category,
            side: suggestedSide(view: view, x: x),
            note: ""
        )
    }
}

enum InspectionPins {
    static func encode(_ pins: [InspectionPin]) -> String {
        let data = (try? JSONEncoder().encode(pins)) ?? Data("[]".utf8)
        return String(decoding: data, as: UTF8.self)
    }

    static func decode(_ json: String) -> [InspectionPin] {
        guard let data = json.data(using: .utf8), !json.isEmpty else { return [] }
        return (try? JSONDecoder().decode([InspectionPin].self, from: data)) ?? []
    }
}
