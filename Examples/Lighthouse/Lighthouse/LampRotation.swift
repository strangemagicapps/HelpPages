import Foundation

/// The rotation of the lamp.
///
/// It gives the position of the lamp at a time. When the speed changes, the
/// lamp continues from its position at that moment, and does not jump.
struct LampRotation: Equatable {
    private(set) var turnsPerMinute: Double
    private var start: Date
    private var turnsAtStart = 0.0

    init(turnsPerMinute: Double, start: Date) {
        self.turnsPerMinute = turnsPerMinute
        self.start = start
    }

    /// The number of turns until a time. The fraction is the position of the
    /// lamp.
    func turns(at date: Date) -> Double {
        turnsAtStart + date.timeIntervalSince(start) / 60 * turnsPerMinute
    }

    mutating func changeSpeed(to turnsPerMinute: Double, at date: Date) {
        turnsAtStart = turns(at: date)
        start = date
        self.turnsPerMinute = turnsPerMinute
    }
}
