import Foundation
@testable import Lighthouse
import Testing

struct LampRotationTests {
    private let start = Date(timeIntervalSinceReferenceDate: 0)

    @Test func `the lamp turns at its speed`() {
        let rotation = LampRotation(turnsPerMinute: 4, start: start)

        #expect(rotation.turns(at: start) == 0)
        #expect(rotation.turns(at: start + 30) == 2)
    }

    @Test func `the lamp does not jump when the speed changes`() {
        var rotation = LampRotation(turnsPerMinute: 4, start: start)
        rotation.changeSpeed(to: 10, at: start + 30)

        #expect(rotation.turns(at: start + 30) == 2)
        #expect(rotation.turns(at: start + 60) == 7)
    }
}
