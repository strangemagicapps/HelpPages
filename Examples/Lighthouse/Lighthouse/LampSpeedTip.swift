import TipKit

/// Tells the keeper about the speed of the lamp. Its button opens a help page.
struct LampSpeedTip: Tip {
    static let learnMoreID = "learn-more"

    var title: Text { Text("Turn the lamp slowly") }

    var message: Text? { Text("Ships can count the flashes more easily.") }

    var actions: [Action] {
        Action(id: Self.learnMoreID, title: "Learn More")
    }
}
