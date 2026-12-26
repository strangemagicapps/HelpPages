extension HelpBook {
    /// The mistakes in the places of the app, in the order of `places`.
    func placeProblems(_ places: [any HelpPlace]) -> [HelpBookProblem] {
        places.compactMap { place in
            let destination = place.destination
            let name = String(describing: place)
            guard let topic = topic(destination.topicID) else {
                return .placeWithMissingTopic(destination.topicID, place: name)
            }
            guard let anchor = destination.anchor, !topic.page.anchors.contains(anchor) else { return nil }
            return .placeWithMissingAnchor(destination, place: name)
        }
    }
}
