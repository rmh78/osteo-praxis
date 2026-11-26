import Foundation

enum BodySketchView: String, Codable, CaseIterable, Identifiable, Sendable {
    case front
    case back
    case side

    var id: String { rawValue }

    var titleKey: String { "appointment.inspection.view.\(rawValue)" }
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
                red: 0x00 / 255.0,
                green: 0x72 / 255.0,
                blue: 0xB2 / 255.0
            )
        case .scar:
            InspectionCategoryStyle(
                titleKey: "appointment.inspection.category.scar",
                symbolName: "bandage.fill",
                red: 0xE6 / 255.0,
                green: 0x9F / 255.0,
                blue: 0x00 / 255.0
            )
        case .skinChange:
            InspectionCategoryStyle(
                titleKey: "appointment.inspection.category.skinChange",
                symbolName: "circle.hexagongrid.fill",
                red: 0xCC / 255.0,
                green: 0x79 / 255.0,
                blue: 0xA7 / 255.0
            )
        case .swellingEdema:
            InspectionCategoryStyle(
                titleKey: "appointment.inspection.category.swellingEdema",
                symbolName: "drop.fill",
                red: 0x56 / 255.0,
                green: 0xB4 / 255.0,
                blue: 0xE9 / 255.0
            )
        case .tissueRelief:
            InspectionCategoryStyle(
                titleKey: "appointment.inspection.category.tissueRelief",
                symbolName: "square.stack.3d.up.fill",
                red: 0xD5 / 255.0,
                green: 0x5E / 255.0,
                blue: 0x00 / 255.0
            )
        case .guardingMovement:
            InspectionCategoryStyle(
                titleKey: "appointment.inspection.category.guardingMovement",
                symbolName: "figure.walk",
                red: 0x00 / 255.0,
                green: 0x9E / 255.0,
                blue: 0x73 / 255.0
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

enum InspectionGeometry {
    static func clamp(_ value: Double) -> Double {
        guard value.isFinite else { return 0 }
        return min(1, max(0, value))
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
