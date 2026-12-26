import HelpViewer
import SwiftUI
import TipKit

/// The main window: the lighthouse and its controls, with a tip and a help
/// button.
struct LighthouseControls: View {
    @Bindable var lighthouse: Lighthouse

    @Environment(\.openHelp) private var openHelp

    var body: some View {
        VStack(spacing: 0) {
            LighthouseScene(lighthouse: lighthouse)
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
                Section {
                    Toggle("Sound the foghorn in fog", isOn: $lighthouse.soundsFoghornInFog)
                } header: {
                    Text("Foghorn")
                } footer: {
                    HelpLink { openHelp(LighthouseHelp.controls) }
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
            .formStyle(.grouped)
        }
        .frame(width: 440)
        .fixedSize(horizontal: false, vertical: true)
    }
}
