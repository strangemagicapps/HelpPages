import Foundation
import Observation

/// The state of the lighthouse. The main window and the live view in the help
/// window use the same one.
@Observable
final class Lighthouse {
    var isLampOn = true
    var soundsFoghornInFog = true

    private(set) var rotation = LampRotation(turnsPerMinute: 4, start: .now)

    var turnsPerMinute: Double {
        get { rotation.turnsPerMinute }
        set { rotation.changeSpeed(to: newValue, at: .now) }
    }
}
