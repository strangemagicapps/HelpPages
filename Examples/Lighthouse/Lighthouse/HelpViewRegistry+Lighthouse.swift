import HelpViewer
import SwiftUI

extension HelpViewRegistry {
    /// The views that the pages of the help book show.
    static func lighthouse(_ lighthouse: Lighthouse) -> HelpViewRegistry {
        var views = HelpViewRegistry()
        views.register("lamp-switch") { LampSwitch(lighthouse: lighthouse) }
        return views
    }
}

/// The switch of the lamp, in a help page. It changes the lamp of the app.
private struct LampSwitch: View {
    @Bindable var lighthouse: Lighthouse

    var body: some View {
        HStack {
            Image(systemName: lighthouse.isLampOn ? "lightbulb.fill" : "lightbulb")
                .foregroundStyle(lighthouse.isLampOn ? .yellow : .primary)
                .accessibilityHidden(true)
            Toggle("Light the lamp", isOn: $lighthouse.isLampOn)
                .toggleStyle(.switch)
        }
    }
}
