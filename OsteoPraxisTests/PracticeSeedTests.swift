import Foundation
import SwiftData
import Testing
@testable import OsteoPraxis

@MainActor
struct PracticeSeedTests {
    @Test func debugLaunchWithoutTheArgumentLeavesTheStoreEmpty() throws {
        let context = try emptyContext()
        try PracticeSeed.installIfRequested(in: context)
        #expect(try context.fetchCount(FetchDescriptor<Patient>()) == 0)
    }

    @Test func theSamplePatientCarriesExampleDocumentation() throws {
        #if SAMPLE_PATIENT
        let context = try emptyContext()
        try PracticeSeed.installSample(in: context)
        let patients = try context.fetch(FetchDescriptor<Patient>())
        let ada = try #require(patients.first { $0.name == "Ada Beispiel" })
        #expect(ada.contactNote == "Nur Testdaten, keine echte Person")
        #expect(ada.gender == .female)
        let theo = try #require(patients.first { $0.name == "Theo Müller" })
        #expect(theo.gender == .male)
        let visits = ada.appointments.sorted { $0.startsAt < $1.startsAt }
        #expect(visits.count == 2)
        #expect(visits[0].chiefComplaint == "Stechende Nackenschmerzen links")
        #expect(SafetyChecklist.isComplete(SafetyChecklist.record(from: visits[0].safetyJSON)))
        #expect(!SafetyChecklist.isComplete(SafetyChecklist.record(from: visits[1].safetyJSON)))
        try PracticeSeed.installSample(in: context)
        #expect(try context.fetchCount(FetchDescriptor<Patient>()) == patients.count)
        #else
        Issue.record("Debug compiles the sample patient")
        #endif
    }

    private func emptyContext() throws -> ModelContext {
        let container = try AppModelContainer.make(inMemory: true)
        return ModelContext(container)
    }
}
