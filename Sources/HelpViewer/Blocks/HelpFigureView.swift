import AppKit
import HelpContent
import SwiftUI

/// An image and its caption. The image is never larger than its own size.
struct HelpFigureView: View {
    let figure: HelpFigure

    /// The image file, or `nil` when it does not exist.
    let file: URL?

    @State private var image: NSImage?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let image {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: image.size.width, maxHeight: image.size.height)
                    .accessibilityLabel(figure.alternativeText)
            } else {
                // The words are better than an empty space.
                Text(figure.alternativeText)
                    .italic()
            }
            if let caption = figure.caption {
                Text(caption)
                    .font(.callout)
            }
        }
        // The image must be there before the page scrolls to a heading below
        // it, because it moves the heading.
        .onChange(of: file, initial: true) {
            image = file.flatMap(NSImage.init(contentsOf:))
        }
    }
}
