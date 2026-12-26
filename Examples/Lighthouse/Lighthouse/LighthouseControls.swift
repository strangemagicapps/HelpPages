import HelpViewer
import SwiftUI
import TipKit

/// The main window: the controls of the lighthouse, with a tip and a help
/// button.
struct LighthouseControls: View {
    @Bindable var lighthouse: Lighthouse

    @Environment(\.openHelp) private var openHelp

    var body: some View {
        Form {
            Section("Lamp") {
                Toggle("Light the lamp", isOn: $lighthouse.isLampOn)
                Slider(value: $lighthouse.turnsPerMinute, in: 1...10, step: 1) {
                    Text("Turns each minute")
                } minimumValueLabel: {
                    Text("1")
                } maximumValueLabel: {
                    Text("10")
                }
                TipView(LampSpeedTip()) { action in
                    guard action.id == LampSpeedTip.learnMoreID else { return }
                    openHelp(LighthouseHelp.lampSpeedTip)
                }
            }
            Section("Foghorn") {
                Toggle("Sound the foghorn in fog", isOn: $lighthouse.soundsFoghornInFog)
            }
            HStack {
                Spacer()
                HelpLink { openHelp(LighthouseHelp.controls) }
            }
        }
        .formStyle(.grouped)
        .frame(width: 440)
        .fixedSize(horizontal: false, vertical: true)
    }
}
