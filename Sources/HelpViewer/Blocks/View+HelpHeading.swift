import SwiftUI

extension View {
    /// Shows a text as a heading, and tells VoiceOver its level.
    ///
    /// - Parameter level: The level, from 1 to 6.
    func helpHeading(level: Int) -> some View {
        font(Self.font(level: level))
            .padding(.top, level == 1 ? 0 : 8)
            .accessibilityAddTraits(.isHeader)
            .accessibilityHeading(Self.accessibilityLevel(level))
    }

    private static func font(level: Int) -> Font {
        switch level {
        case 1: .largeTitle.bold()
        case 2: .title2.bold()
        case 3: .title3.bold()
        default: .headline
        }
    }

    private static func accessibilityLevel(_ level: Int) -> AccessibilityHeadingLevel {
        switch level {
        case 1: .h1
        case 2: .h2
        case 3: .h3
        case 4: .h4
        case 5: .h5
        case 6: .h6
        default: .unspecified
        }
    }
}
