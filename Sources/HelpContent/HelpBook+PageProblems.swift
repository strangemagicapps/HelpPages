import Foundation

extension HelpBook {
    /// The mistakes in the heading IDs, links, images and custom blocks of all
    /// the topics, in the order of the topics. The same mistake in one file
    /// shows one time.
    var pageProblems: [HelpBookProblem] {
        topics.flatMap { topic in
            let blocks = topic.page.blocks.flatMap(\.withDescendants)
            let blockProblems = blocks.flatMap { block in
                block.styledTexts.flatMap { problems(in: $0, fileName: topic.fileName) }
                    + problems(inFigureOf: block, fileName: topic.fileName)
            }
            var found: Set<HelpBookProblem> = []
            return (repeatedHeadingIDs(in: topic) + blockProblems + viewsWithoutText(in: topic, blocks: blocks))
                .filter { found.insert($0).inserted }
        }
    }

    /// The IDs that more than one heading of a topic has. The parser never
    /// makes the same anchor twice, so an anchor that repeats is an ID.
    private func repeatedHeadingIDs(in topic: HelpTopic) -> [HelpBookProblem] {
        var found: Set<String> = []
        return topic.page.anchors
            .filter { !found.insert($0).inserted }
            .map { .repeatedHeadingID($0, fileName: topic.fileName) }
    }

    private func problems(in text: AttributedString, fileName: String) -> [HelpBookProblem] {
        let links = text.runs[\.link].compactMap { url, _ in
            url.flatMap { problem(ofLink: $0, fileName: fileName) }
        }
        let images = text.runs[\.imageURL].flatMap { url, range in
            url.map { url in
                problems(
                    ofImage: HelpFigure.path(of: url),
                    alternativeText: AttributedString(text[range]).alternativeTextOfImage,
                    fileName: fileName
                )
            } ?? []
        }
        return links + images
    }

    private func problems(inFigureOf block: HelpBlock, fileName: String) -> [HelpBookProblem] {
        guard case .figure(let figure) = block else { return [] }
        return problems(ofImage: figure.path, alternativeText: figure.alternativeText, fileName: fileName)
    }

    /// The custom blocks with no text. Foundation drops an empty code block, so
    /// the page does not have it. Thus, this looks for the names in the
    /// Markdown text.
    private func viewsWithoutText(in topic: HelpTopic, blocks: [HelpBlock]) -> [HelpBookProblem] {
        let described = blocks.compactMap { block -> String? in
            guard case .custom(let custom) = block, !custom.alternativeText.allSatisfy(\.isWhitespace) else { return nil }
            return custom.name
        }
        return topic.markdown.matches(of: /(?:```|~~~)[ \t]*help-view[ \t]+([^\r\n]+)/)
            .map { $0.output.1.trimmingCharacters(in: .whitespaces) }
            .filter { !described.contains($0) }
            .map { .viewWithoutAlternativeText($0, fileName: topic.fileName) }
    }

    /// The custom blocks that have a name that is not in `names`.
    func unknownViews(names: Set<String>) -> [HelpBookProblem] {
        topics.flatMap { topic in
            topic.page.blocks.flatMap(\.withDescendants).compactMap { block in
                guard case .custom(let custom) = block, !names.contains(custom.name) else { return nil }
                return .unknownView(custom.name, fileName: topic.fileName)
            }
        }
    }

    private func problem(ofLink url: URL, fileName: String) -> HelpBookProblem? {
        switch LinkTarget(url) {
        case .website:
            return nil
        case .page(let destination):
            guard let topic = topic(destination.topicID) else {
                return .linkToMissingTopic(destination.topicID, fileName: fileName)
            }
            guard let anchor = destination.anchor, !topic.page.anchors.contains(anchor) else { return nil }
            return .linkToMissingAnchor(destination, fileName: fileName)
        case nil:
            return .unknownLink(url.absoluteString, fileName: fileName)
        }
    }

    private func problems(ofImage path: String, alternativeText: String, fileName: String) -> [HelpBookProblem] {
        var problems: [HelpBookProblem] = []
        if imageFile(at: path) == nil { problems.append(.missingImage(path: path, fileName: fileName)) }
        if alternativeText.isEmpty { problems.append(.imageWithoutAlternativeText(path: path, fileName: fileName)) }
        return problems
    }
}
