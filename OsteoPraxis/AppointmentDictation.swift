import Foundation
import Observation

@MainActor
@Observable
final class AppointmentDictation {
    let engine: DictationEngine
    var phase: EnginePhase = .idle
    var status: PipelineStatus = .checking
    var target: Appointment?

    init(engine: DictationEngine) {
        self.engine = engine
        engine.onPhaseChange = { [weak self] phase in
            self?.phase = phase
        }
        engine.onCapture = { [weak self] capture in
            self?.apply(capture)
        }
    }

    func refresh() async {
        await engine.refresh()
        status = engine.status
    }

    func start() async {
        engine.status = status
        await engine.startRecording()
    }

    func stop() {
        engine.stopRecording()
    }

    func cancel() {
        engine.cancel()
    }

    func dismissFailure() {
        engine.dismissFailure()
    }

    func waitForWork() async {
        await engine.waitForWork()
    }

    private func apply(_ capture: DictationCapture) {
        guard let appointment = target else { return }
        let outcome = capture.extractionStatus == .ok ? capture.outcome : nil
        let next = AppointmentAnamnesis.prefill(
            transcript: capture.transcript,
            outcome: outcome,
            into: AppointmentNote.load(from: appointment),
            followUp: appointment.isFollowUp
        )
        next.persist(to: appointment)
    }
}
