import Foundation
import SwiftData
import Testing
@testable import OsteoPraxis

struct InspectionGeometryTests {
    @Test func clampMapsValuesOntoTheUnitInterval() {
        #expect(InspectionGeometry.clamp(-0.2) == 0)
        #expect(InspectionGeometry.clamp(1.4) == 1)
        #expect(InspectionGeometry.clamp(0.37) == 0.37)
        #expect(InspectionGeometry.clamp(.nan) == 0)
    }

    @Test func frontSuggestedSideUsesTheAnatomicalEdges() {
        #expect(InspectionGeometry.suggestedSide(view: .front, x: 0.419) == .right)
        #expect(InspectionGeometry.suggestedSide(view: .front, x: 0.42) == .midline)
        #expect(InspectionGeometry.suggestedSide(view: .front, x: 0.58) == .midline)
        #expect(InspectionGeometry.suggestedSide(view: .front, x: 0.581) == .left)
        #expect(InspectionGeometry.suggestedSide(view: .front, x: 0.5) == .midline)
    }

    @Test func backSuggestedSideMirrorsTheFront() {
        #expect(InspectionGeometry.suggestedSide(view: .back, x: 0.419) == .left)
        #expect(InspectionGeometry.suggestedSide(view: .back, x: 0.42) == .midline)
        #expect(InspectionGeometry.suggestedSide(view: .back, x: 0.58) == .midline)
        #expect(InspectionGeometry.suggestedSide(view: .back, x: 0.581) == .right)
        #expect(InspectionGeometry.suggestedSide(view: .back, x: 0.5) == .midline)
    }

    @Test func sideViewNeverGuessesPatientSide() {
        #expect(InspectionGeometry.suggestedSide(view: .side, x: 0.2) == nil)
        #expect(InspectionGeometry.suggestedSide(view: .side, x: 0.5) == nil)
        #expect(InspectionGeometry.suggestedSide(view: .side, x: 0.9) == nil)
        let pin = InspectionGeometry.place(
            view: .side,
            x: 0.2,
            y: 0.4,
            category: .scar,
            id: UUID()
        )
        #expect(pin.side == nil)
        #expect(pin.note.isEmpty)
    }
}

struct InspectionPinsCodecTests {
    @Test func roundTripKeepsIdentityCoordinatesCategorySideAndNote() throws {
        let id = UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE")!
        let nilSide = InspectionPin(
            id: id,
            view: .front,
            x: -0.2,
            y: 1.4,
            category: .scar,
            side: nil,
            note: "narbe am schulterblatt"
        )
        #expect(nilSide.x == 0)
        #expect(nilSide.y == 1)

        let chosenID = UUID(uuidString: "11111111-2222-3333-4444-555555555555")!
        let chosenSide = InspectionPin(
            id: chosenID,
            view: .back,
            x: 0.25,
            y: 0.4,
            category: .swellingEdema,
            side: .left,
            note: "oedem"
        )

        let encoded = InspectionPins.encode([nilSide, chosenSide])
        let decoded = InspectionPins.decode(encoded)
        #expect(decoded == [nilSide, chosenSide])
        #expect(decoded[0].id == id)
        #expect(decoded[0].view == .front)
        #expect(decoded[0].x == 0)
        #expect(decoded[0].y == 1)
        #expect(decoded[0].category == .scar)
        #expect(decoded[0].side == nil)
        #expect(decoded[0].note == "narbe am schulterblatt")
        #expect(decoded[1].side == .left)
        #expect(decoded[1].note == "oedem")
    }

    @Test func decodeClampsCoordinatesFromJSON() {
        let json = """
        [{"id":"AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE","view":"front","x":1.5,"y":-0.3,"category":"scar","note":""}]
        """
        let pins = InspectionPins.decode(json)
        #expect(pins.count == 1)
        #expect(pins[0].x == 1)
        #expect(pins[0].y == 0)
        #expect(pins[0].side == nil)
    }

    @Test func assetNameResolvesEveryFigureAndView() {
        let expected: [InspectionBodyFigure: [BodySketchView: String]] = [
            .female: [
                .front: "BodySketchFemaleFront",
                .back: "BodySketchFemaleBack",
                .side: "BodySketchFemaleSide"
            ],
            .male: [
                .front: "BodySketchMaleFront",
                .back: "BodySketchMaleBack",
                .side: "BodySketchMaleSide"
            ]
        ]
        for figure in InspectionBodyFigure.allCases {
            for view in BodySketchView.allCases {
                #expect(figure.assetName(for: view) == expected[figure]?[view])
            }
        }
        #expect(InspectionBodyFigure.allCases.count * BodySketchView.allCases.count == 6)
    }

    @Test func invalidJSONDecodesToAnEmptyPinList() {
        #expect(InspectionPins.decode("").isEmpty)
        #expect(InspectionPins.decode("not json").isEmpty)
        #expect(InspectionPins.decode("{]").isEmpty)
        #expect(InspectionPins.decode("[]").isEmpty)
    }
}

@MainActor
struct InspectionStoreTests {
    @Test func saveAndFetchPinsDirectionPostureBreathingSkinAndNote() throws {
        let container = try AppModelContainer.make(inMemory: true)
        let context = ModelContext(container)
        let patient = Patient(name: "Ada Beispiel", dateOfBirth: Date(timeIntervalSince1970: 0))
        context.insert(patient)
        let appointment = AppointmentFactory.make(
            for: patient,
            startsAt: Date(timeIntervalSince1970: 10),
            status: .inProgress
        )
        context.insert(appointment)
        let pinID = UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE")!
        appointment.visualFindingsNote = "Sichtbefund als Text"
        appointment.breathing = "ruhig"
        appointment.skin = "unauffaellig"
        appointment.inspectionDirection = .feetToHead
        appointment.postureType = .anterior
        appointment.inspectionPins = [
            InspectionGeometry.place(
                view: .front,
                x: 0.25,
                y: 0.4,
                category: .postureAsymmetry,
                id: pinID
            )
        ]
        try context.save()

        let stored = try context.fetch(FetchDescriptor<Appointment>())
        #expect(stored.count == 1)
        let row = try #require(stored.first)
        #expect(row.visualFindingsNote == "Sichtbefund als Text")
        #expect(row.breathing == "ruhig")
        #expect(row.skin == "unauffaellig")
        #expect(row.inspectionDirection == .feetToHead)
        #expect(row.inspectionFigure == .female)
        appointment.inspectionFigure = .male
        let pinsBefore = appointment.inspectionPins
        try context.save()
        let maleRow = try #require(try context.fetch(FetchDescriptor<Appointment>()).first)
        #expect(maleRow.inspectionFigure == .male)
        #expect(maleRow.inspectionFigureRaw == "male")
        #expect(maleRow.inspectionPins == pinsBefore)
        #expect(row.postureType == .anterior)
        #expect(row.inspectionPins.count == 1)
        #expect(row.inspectionPins[0].id == pinID)
        #expect(row.inspectionPins[0].view == .front)
        #expect(row.inspectionPins[0].x == 0.25)
        #expect(row.inspectionPins[0].y == 0.4)
        #expect(row.inspectionPins[0].category == .postureAsymmetry)
        #expect(row.inspectionPins[0].side == .right)
        #expect(StoreSchemaMark.current == "c03")
    }

    @Test func olderAppointmentKeepsTheVisualNoteAndEmptyInspectionFields() throws {
        let container = try AppModelContainer.make(inMemory: true)
        let context = ModelContext(container)
        let patient = Patient(name: "Theo Müller", dateOfBirth: Date(timeIntervalSince1970: 0))
        context.insert(patient)
        let appointment = AppointmentFactory.make(
            for: patient,
            startsAt: Date(timeIntervalSince1970: 10),
            status: .inProgress
        )
        context.insert(appointment)
        appointment.visualFindingsNote = "Sichtbefund als Text"
        try context.save()

        let stored = try context.fetch(FetchDescriptor<Appointment>())
        let row = try #require(stored.first)
        #expect(row.visualFindingsNote == "Sichtbefund als Text")
        #expect(row.inspectionPins.isEmpty)
        #expect(row.breathing.isEmpty)
        #expect(row.skin.isEmpty)
        #expect(row.inspectionDirection == nil)
        #expect(row.postureType == nil)
        #expect(row.inspectionPinsJSON == "[]")
        #expect(row.inspectionFigureRaw.isEmpty)
        #expect(row.inspectionFigure == .female)
        row.inspectionFigureRaw = "other"
        #expect(row.inspectionFigure == .female)
    }
}
