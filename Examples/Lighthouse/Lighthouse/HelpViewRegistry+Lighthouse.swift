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

/// The lighthouse and the switch of its lamp, in a help page. It changes the
/// lamp of the app.
private struct LampSwitch: View {
    @Bindable var lighthouse: Lighthouse

    var body: some View {
        VStack(alignment: .leading) {
            LighthouseScene(lighthouse: lighthouse)
                .frame(maxWidth: 360)
                .clipShape(.rect(cornerRadius: 8))
            Toggle("Light the lamp", isOn: $lighthouse.isLampOn)
                .toggleStyle(.switch)
        }
    }
}
