#if DEBUG
import HelpContent
import SwiftUI

#Preview("Help window") {
    HelpView(navigator: HelpNavigator(book: .preview, views: .preview))
        .frame(width: 900, height: 640)
}

extension HelpViewRegistry {
    /// The views of the preview book.
    static var preview: HelpViewRegistry {
        var views = HelpViewRegistry()
        views.register("lamp-preview") { LampPreview() }
        return views
    }
}

/// A live view with a control, as an app can have.
private struct LampPreview: View {
    @State private var isOn = true

    var body: some View {
        HStack {
            Image(systemName: isOn ? "lightbulb.fill" : "lightbulb")
                .foregroundStyle(isOn ? .yellow : .primary)
                .accessibilityHidden(true)
            Toggle(isOn: $isOn) { Text(verbatim: "Lamp") }
        }
    }
}

extension HelpBook {
    /// A small book that shows each type of block.
    static let preview = HelpBook(
        language: "en-GB",
        title: "Lighthouse Help",
        introduction: "Learn how to look after a lighthouse.",
        sections: [
            BookSection(title: "Every Night", topicIDs: ["light-the-lamp"]),
            BookSection(title: "Every Week", topicIDs: ["clean-the-lens"]),
        ],
        topics: [
            HelpTopic(
                id: "light-the-lamp",
                title: "Light the Lamp",
                summary: "Start the lamp at sunset.",
                keywords: ["switch on"],
                markdown: """
                Push the **green** button, then *wait*. Keep [the lens](help:clean-the-lens) clean, \
                or read [more](https://example.com) and look for `READY`.

                > [!NOTE]
                > The lamp turns.

                > [!TIP]
                > Work before it is dark.

                > [!IMPORTANT]
                > Wear gloves.

                > [!WARNING]
                > The lamp is hot.

                > [!CAUTION]
                > Do not look at the lamp.

                ```help-view lamp-preview
                A lamp that you can switch on and off.
                ```

                ## Find the Switch

                1. Open the door.
                2. Go up the stairs:
                   - Hold the rail.
                   - Go slowly.
                3. Push the switch.

                | Colour | Time | Turns |
                |:--|:-:|--:|
                | Red | Night | 12 |
                | White | Fog | 3 |

                ---

                ![A round information sign](AlertNoteIcon.icns "The sign on the door")

                > The sea is calm tonight.

                ```
                lamp on
                lamp turn --slow
                ```
                """,
                fileName: "light-the-lamp.md"
            ),
            HelpTopic(
                id: "clean-the-lens",
                title: "Clean the Lens",
                summary: "Keep the light clear.",
                markdown: "# Clean the Lens\n\nUse a soft cloth. Then [find the switch](help:light-the-lamp#find-the-switch).",
                fileName: "clean-the-lens.md"
            ),
        ],
        // This folder of macOS has images that a preview can use.
        folder: URL(filePath: "/System/Library/CoreServices/CoreTypes.bundle/Contents/Resources", directoryHint: .isDirectory)
    )
}
#endif
