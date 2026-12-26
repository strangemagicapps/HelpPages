import Foundation
import HelpContent
import OSLog

extension HelpNavigator {
    private static let logger = Logger(subsystem: "HelpPages", category: "HelpNavigator")

    /// Makes a navigator with a help book from the resources of the app.
    ///
    /// If the book cannot load, this writes the error to the log. The help
    /// window then has no topics, and tells the reader that help is not
    /// available. Help never stops the app from opening.
    ///
    /// In a debug build, this also writes the problems of the book and the
    /// places to the log.
    ///
    /// - Parameters:
    ///   - name: The name of the folder of the book. It is also the title of
    ///     the window and of the help item when the book cannot load.
    ///   - bundle: The bundle that has the folder in its resources.
    ///   - views: The live views that the pages of the book show.
    ///   - places: The places in the app that open a page of the book. Only a
    ///     debug build uses them.
    public convenience init(
        bookNamed name: String,
        in bundle: Bundle = .main,
        views: HelpViewRegistry = HelpViewRegistry(),
        places: [any HelpPlace] = []
    ) {
        let folder = (bundle.resourceURL ?? bundle.bundleURL).appending(path: name, directoryHint: .isDirectory)
        let book: HelpBook
        do {
            book = try HelpBook(contentsOf: folder)
        } catch {
            Self.logger.error("The help book cannot load: \(error)")
            // There is no book to check. Each place would be a problem.
            self.init(book: Self.unavailableBook(named: name, folder: folder), views: views)
            return
        }
        #if DEBUG
        self.init(book: book, views: views, places: places) { problems in
            Self.logger.error("The help book has problems: \(String(describing: problems))")
        }
        #else
        self.init(book: book, views: views)
        #endif
    }

    /// Makes an empty book that tells the reader that help is not available.
    private static func unavailableBook(named name: String, folder: URL) -> HelpBook {
        HelpBook(
            // The language of the message, not of the book that cannot load.
            language: #bundle.preferredLocalizations.first ?? "en-GB",
            title: name,
            introduction: String(localized: "Help isn’t available. Install the app again to get it back.", bundle: #bundle),
            sections: [],
            topics: [],
            folder: folder
        )
    }
}
