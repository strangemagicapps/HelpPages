import AppKit
import HelpContent
import Observation

/// The place that a help window shows, and the places before and after it.
///
/// An app makes one navigator for its help book, and keeps it in a `@State`
/// property of its `App` type. It gives the navigator to ``HelpWindow``, and
/// puts ``openHelp`` in the environment of its other scenes:
///
/// ```swift
/// @main
/// struct LighthouseApp: App {
///     @State private var help = HelpNavigator(bookNamed: "Lighthouse Help")
///
///     var body: some Scene {
///         WindowGroup {
///             LampSettings()
///         }
///         .environment(\.openHelp, help.openHelp)
///
///         HelpWindow(navigator: help)
///     }
/// }
/// ```
///
/// See <doc:Add-help-to-an-app> for all the steps.
@MainActor
@Observable
public final class HelpNavigator {
    /// The book that the window shows. If the book cannot load, this is an
    /// empty book that tells the reader that help is not available.
    public let book: HelpBook

    /// The live views of the app. They never change, so they are not observed.
    @ObservationIgnored let views: HelpViewRegistry

    /// The page that the window shows, or `nil` for the home page.
    private(set) var destination: HelpDestination?

    /// The text in the search field. The window shows the results when this
    /// is not empty.
    var searchText = "" {
        didSet {
            guard searchText != oldValue else { return }
            searchResults = index.results(for: searchText)
        }
    }

    /// The places that match ``searchText``, with the best match first.
    private(set) var searchResults: [HelpSearchResult] = []

    /// A number that changes each time the window must go to
    /// ``destination``. It changes also when the destination is the same,
    /// because the person can scroll away and then use the same link again.
    private(set) var visit = 0

    /// Opens the help window, or brings it to the front. ``HelpWindow`` sets
    /// this.
    @ObservationIgnored var showWindow: (() -> Void)?

    /// The search of the Help menu, after ``registerMenuSearch(with:)``.
    /// The navigator keeps it, and thus knows that the search is registered.
    @ObservationIgnored private var menuSearch: HelpMenuSearch?

    private var backPlaces: [HelpDestination?] = []
    private var forwardPlaces: [HelpDestination?] = []
    @ObservationIgnored let index: HelpSearchIndex

    /// Makes a navigator that shows the home page of a book.
    ///
    /// - Parameters:
    ///   - book: The help book.
    ///   - views: The live views that the pages of the book show.
    ///   - places: The places in the app that open a page of the book. The
    ///     navigator only checks them, for `onProblems`.
    ///   - onProblems: Called one time with the problems of the book and the
    ///     places, if there are any. The window never shows them. Use this in
    ///     tests and debug builds only, because the check reads the folder of
    ///     the book.
    public init(
        book: HelpBook,
        views: HelpViewRegistry = HelpViewRegistry(),
        places: [any HelpPlace] = [],
        onProblems: (([HelpBookProblem]) -> Void)? = nil
    ) {
        self.book = book
        self.views = views
        index = HelpSearchIndex(book: book)
        if let onProblems {
            let problems = book.problems(viewNames: views.names, places: places)
            if !problems.isEmpty { onProblems(problems) }
        }
    }

    /// The topic that the window shows, or `nil` for the home page.
    var topic: HelpTopic? {
        destination.flatMap { book.topic($0.topicID) }
    }

    /// `true` when the search field has text that is not only spaces.
    var isSearching: Bool {
        !searchText.allSatisfy(\.isWhitespace)
    }

    /// The topic that the sidebar selects. A new value opens the topic.
    var selectedTopicID: TopicID? {
        get { destination?.topicID }
        set {
            guard let newValue, newValue != destination?.topicID else { return }
            open(HelpDestination(topicID: newValue))
        }
    }

    // MARK: - The Help menu

    /// Puts the topics of the book in the search of the Help menu.
    ///
    /// ``HelpWindow`` calls this each time SwiftUI evaluates its `body`. Only
    /// the first call registers a search, because two search objects would show
    /// each topic two times.
    ///
    /// - Parameter register: Gives the search to AppKit. A test replaces it.
    func registerMenuSearch(
        with register: (HelpMenuSearch) -> Void = { NSApplication.shared.registerUserInterfaceItemSearchHandler($0) }
    ) {
        guard menuSearch == nil else { return }
        let search = HelpMenuSearch(navigator: self)
        menuSearch = search
        register(search)
    }

    // MARK: - Movement

    /// Shows a page, and ends a search.
    ///
    /// If the book does not have the topic, this shows the home page. Thus, a
    /// person who asks for help always gets some.
    func open(_ destination: HelpDestination) {
        show(book.topic(destination.topicID) == nil ? nil : destination)
    }

    /// Shows the home page, and ends a search.
    func goHome() {
        show(nil)
    }

    var canGoBack: Bool { !backPlaces.isEmpty }
    var canGoForward: Bool { !forwardPlaces.isEmpty }

    /// Shows the place before this one, and ends a search.
    func goBack() {
        guard let place = backPlaces.popLast() else { return }
        forwardPlaces.append(destination)
        go(to: place)
    }

    /// Shows the place that Back came from, and ends a search.
    func goForward() {
        guard let place = forwardPlaces.popLast() else { return }
        backPlaces.append(destination)
        go(to: place)
    }

    private func show(_ place: HelpDestination?) {
        if place != destination {
            backPlaces.append(destination)
            forwardPlaces = []
        }
        go(to: place)
    }

    private func go(to place: HelpDestination?) {
        searchText = ""
        destination = place
        visit += 1
    }
}
