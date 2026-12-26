import AppKit
import HelpContent
@testable import HelpViewer
import SwiftUI
import Testing

@MainActor
@Suite struct HelpViewRegistryTests {
    /// A book with one page that has a place for a view.
    private static func book(viewName: String) -> HelpBook {
        HelpBook(
            language: "en-GB",
            title: "Lighthouse Help",
            introduction: "Look after a lighthouse.",
            sections: [BookSection(title: "Every Night", topicIDs: ["lamp"])],
            topics: [
                HelpTopic(
                    id: "lamp",
                    title: "Lamp",
                    summary: "The lamp.",
                    markdown: "```help-view \(viewName)\nA lamp that turns.\n```",
                    fileName: "lamp.md"
                ),
            ],
            folder: URL(filePath: "/no-such-folder")
        )
    }

    /// Counts how many times the registered view appears.
    private final class Appearances {
        var count = 0
    }

    private static func views(_ appearances: Appearances) -> HelpViewRegistry {
        var views = HelpViewRegistry()
        views.register("lamp-preview") {
            Color.yellow
                .frame(height: 50)
                .onAppear { appearances.count += 1 }
        }
        return views
    }

    /// Puts the page into a window that never goes on the screen.
    private static func showPage(of navigator: HelpNavigator) async throws {
        navigator.open(HelpDestination(topicID: "lamp"))
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 600, height: 400),
            styleMask: [.titled],
            backing: .buffered,
            defer: true
        )
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: HelpDetail(navigator: navigator))
        window.contentView?.layoutSubtreeIfNeeded()
        try await Task.sleep(for: .milliseconds(100))
        window.contentView = nil
    }

    @Test func `a page shows the view that has the name of the custom block`() async throws {
        let appearances = Appearances()
        var reports: [[HelpBookProblem]] = []
        let navigator = HelpNavigator(book: Self.book(viewName: "lamp-preview"), views: Self.views(appearances)) {
            reports.append($0)
        }

        try await Self.showPage(of: navigator)

        #expect(appearances.count == 1)
        #expect(reports.isEmpty)
    }

    @Test func `an unknown name shows no view, and is a problem`() async throws {
        let appearances = Appearances()
        var reports: [[HelpBookProblem]] = []
        let navigator = HelpNavigator(book: Self.book(viewName: "fog-preview"), views: Self.views(appearances)) {
            reports.append($0)
        }

        try await Self.showPage(of: navigator)

        #expect(appearances.count == 0)
        #expect(reports == [[.unknownView("fog-preview", fileName: "lamp.md")]])
    }

    @Test func `the registry gives its names, and a second view replaces the first`() {
        var views = HelpViewRegistry()
        views.register("lamp-preview") { Text(verbatim: "First") }
        views.register("lamp-preview") { Text(verbatim: "Second") }

        #expect(views.names == ["lamp-preview"])
        #expect(views.view(named: "fog-preview") == nil)
    }
}
