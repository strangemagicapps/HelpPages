import Observation

/// The state of the lighthouse. The main window and the live view in the help
/// window use the same one.
@Observable
final class Lighthouse {
    var isLampOn = false

    /// The number of turns of the lamp in one minute.
    var turnsPerMinute = 4.0

    var soundsFoghornInFog = true
}
