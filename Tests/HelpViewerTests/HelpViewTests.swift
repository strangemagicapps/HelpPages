import AppKit
import HelpContent
@testable import HelpViewer
import SwiftUI
import Testing

/// Tests that put the help view into a window. The window never goes on the
/// screen, so the tests do not disturb the person who runs them.
@MainActor
@Suite struct HelpViewTests {
    private static func window(_ navigator: HelpNavigator) -> NSWindow {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 900, height: 640),
            styleMask: [.titled, .resizable],
            backing: .buffered,
            defer: true
        )
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: HelpView(navigator: navigator))
        window.contentView?.layoutSubtreeIfNeeded()
        return window
    }

    @Test func `the help view goes into a window and shows each type of place`() throws {
        let navigator = HelpNavigator(book: .preview, views: .preview)
        let window = Self.window(navigator)
        defer { window.contentView = nil }
        let content = try #require(window.contentView)

        for topic in navigator.book.topics {
            navigator.open(HelpDestination(topicID: topic.id))
            content.layoutSubtreeIfNeeded()
        }
        navigator.searchText = "lamp"
        content.layoutSubtreeIfNeeded()
        navigator.searchText = "submarine"
        content.layoutSubtreeIfNeeded()
        navigator.goHome()
        content.layoutSubtreeIfNeeded()

        #expect(!window.isVisible)
    }

    @Test func `the preview book has no problems`() {
        #expect(HelpBook.preview.problems(viewNames: HelpViewRegistry.preview.names).isEmpty)
    }
}
