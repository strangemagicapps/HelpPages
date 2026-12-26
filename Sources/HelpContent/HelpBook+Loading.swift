import Foundation

extension HelpBook {
    /// The version of the book format that this package reads. A tool that
    /// makes a book writes it as `formatVersion` in `book.json`.
    ///
    /// The format has its own version, which is not the version of the package.
    public static let formatVersion = 1

    /// Loads a help book from its folder, off the actor of the caller.
    ///
    /// See ``init(contentsOf:)`` for the contents of the folder.
    ///
    /// - Throws: The same errors as ``init(contentsOf:)``.
    @concurrent
    public static func load(from folder: URL) async throws -> HelpBook {
        try HelpBook(contentsOf: folder)
    }

    /// Loads a help book from its folder, on the actor of the caller.
    ///
    /// Use this when the app makes its scenes, because it cannot wait there.
    /// To load a very large book, use ``load(from:)``.
    ///
    /// The folder has a `book.json` file and one Markdown file (`.md`) for
    /// each topic. The topic files are directly in the folder, not in a
    /// subfolder.
    ///
    /// This loads one folder, and does not choose a language. An app that has
    /// a folder for each locale chooses the folder before it calls this.
    ///
    /// - Throws: ``BookLoadingError`` if a file has a mistake, or a Cocoa
    ///   error if the folder or a file cannot be read.
    public init(contentsOf folder: URL) throws {
        let outline = try Self.outline(in: folder)
        let topics = try Self.topicFiles(in: folder).map { file in
            try HelpTopic(contentsOf: file)
        }
        self.init(
            language: outline.language,
            title: outline.title,
            introduction: outline.introduction,
            sections: outline.sections,
            topics: topics,
            folder: folder
        )
    }

    private static func outline(in folder: URL) throws -> BookOutline {
        let data = try Data(contentsOf: folder.appending(path: BookOutline.fileName))
        do {
            return try JSONDecoder().decode(BookOutline.self, from: data)
        } catch let error as DecodingError {
            throw BookLoadingError.unreadableOutline(reason: String(describing: error))
        }
    }

    private static func topicFiles(in folder: URL) throws -> [URL] {
        try FileManager.default
            .contentsOfDirectory(at: folder, includingPropertiesForKeys: nil, options: .skipsHiddenFiles)
            .filter { $0.pathExtension.lowercased() == "md" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
    }
}

extension HelpTopic {
    /// Reads a topic from its file.
    init(contentsOf file: URL) throws {
        let fileName = file.lastPathComponent
        let text = try String(contentsOf: file, encoding: .utf8)
        do throws(TopicHeaderError) {
            let header = try TopicHeader(text: text)
            self.init(
                id: header.id,
                title: header.title,
                summary: header.summary,
                keywords: header.keywords,
                markdown: header.remainingText,
                fileName: fileName
            )
        } catch {
            throw BookLoadingError.invalidHeader(fileName: fileName, error)
        }
    }
}
