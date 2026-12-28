extension HelpBook {
    /// Finds the mistakes in the book. The array is empty for a correct book.
    ///
    /// The order is always the same: an unknown language, then repeated IDs,
    /// then missing topics, then unlisted topics, then the heading IDs, links
    /// and images of each topic, then unknown views, then the places of the
    /// app.
    ///
    /// - Parameters:
    ///   - viewNames: The names of the views that the app registers for custom
    ///     blocks. With `nil`, this does not look for unknown views.
    ///   - places: The places in the app that open a page of the book.
    public func problems(viewNames: Set<String>? = nil, places: [any HelpPlace] = []) -> [HelpBookProblem] {
        unknownLanguage + repeatedTopicIDs + missingTopics + unlistedTopics + pageProblems
            + (viewNames.map(unknownViews) ?? []) + placeProblems(places)
    }

    private var repeatedTopicIDs: [HelpBookProblem] {
        Dictionary(grouping: topics, by: \.id)
            .filter { $0.value.count > 1 }
            .sorted { $0.key.rawValue < $1.key.rawValue }
            .map { .repeatedTopicID($0.key, fileNames: $0.value.map(\.fileName)) }
    }

    private var missingTopics: [HelpBookProblem] {
        let known = Set(topics.map(\.id))
        return sections.flatMap { section in
            section.topicIDs
                .filter { !known.contains($0) }
                .map { .missingTopic($0, sectionTitle: section.title) }
        }
    }

    private var unlistedTopics: [HelpBookProblem] {
        let listed = Set(sections.flatMap(\.topicIDs))
        return topics
            .filter { !listed.contains($0.id) }
            .map { .unlistedTopic($0.id, fileName: $0.fileName) }
    }
}
