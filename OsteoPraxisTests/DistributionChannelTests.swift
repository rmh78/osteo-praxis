import Foundation
import Testing
@testable import OsteoPraxis

struct DistributionChannelTests {
    @Test func sandboxIsInternal() {
        #expect(DistributionChannel.from(.environment(.sandbox)) == .`internal`)
    }

    @Test func xcodeIsInternal() {
        #expect(DistributionChannel.from(.environment(.xcode)) == .`internal`)
    }

    @Test func productionIsHidden() {
        #expect(DistributionChannel.from(.environment(.production)) == .hidden)
    }

    @Test func failedReadIsHidden() {
        #expect(DistributionChannel.from(.failed) == .hidden)
    }

    @Test @MainActor func resolveOnceKeepsTheFirstChannel() async {
        let box = ReadBox()
        let gate = DistributionGate(arguments: [], read: {
            box.count += 1
            if box.count == 1 {
                return .environment(.sandbox)
            }
            return .environment(.production)
        })
        #expect(gate.channel == .hidden)
        await gate.resolveOnce()
        #expect(gate.channel == .`internal`)
        await gate.resolveOnce()
        #expect(gate.channel == .`internal`)
        #expect(box.count == 1)
    }

    @Test @MainActor func launchArgumentSkipsTheReader() async {
        let box = ReadBox()
        let gate = DistributionGate(arguments: ["-uiTestDistribution", "hidden"], read: {
            box.count += 1
            return .environment(.sandbox)
        })
        await gate.resolveOnce()
        #expect(gate.channel == .hidden)
        #expect(box.count == 0)
    }
}

private final class ReadBox: @unchecked Sendable {
    var count = 0
}
