import AppKit
import HelpContent
@testable import HelpViewer
import SwiftUI
import Testing

/// Tests that the page scrolls to a heading. The window never goes on the
/// screen, so the tests do not disturb the person who runs them.
@MainActor
@Suite struct HelpScrollTests {
    private static let heading = HelpDestination(topicID: "light-the-lamp", anchor: "find-the-switch")

    private let navigator = HelpNavigator(book: .preview)
    private let window: NSWindow

    init() {
        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 800, height: 300),
            styleMask: [.titled],
            backing: .buffered,
            defer: true
        )
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: HelpDetail(navigator: navigator))
        window.contentView?.layoutSubtreeIfNeeded()
    }

    /// The vertical scroll view of the page. A code block has one too, but it
    /// is not as tall.
    private var page: NSScrollView? {
        func scrollViews(in view: NSView) -> [NSScrollView] {
            (view as? NSScrollView).map { [$0] } ?? view.subviews.flatMap(scrollViews)
        }
        return window.contentView.flatMap { scrollViews(in: $0).max { $0.frame.height < $1.frame.height } }
    }

    private var offset: CGFloat { page?.contentView.bounds.minY ?? 0 }

    /// Waits for the page to scroll, for a maximum of 2 seconds.
    private func waitUntil(_ condition: () -> Bool) async throws -> Bool {
        for _ in 0..<200 {
            window.contentView?.layoutSubtreeIfNeeded()
            if condition() { return true }
            try await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }

    @Test func `a page opens at a heading, and returns to it after a scroll`() async throws {
        navigator.open(Self.heading)
        #expect(try await waitUntil { offset > 100 })
        let headingOffset = offset

        // The person scrolls away, and uses the same link again.
        let page = try #require(page)
        page.contentView.scroll(to: .zero)
        page.reflectScrolledClipView(page.contentView)
        try #require(offset == 0)
        navigator.open(Self.heading)

        #expect(try await waitUntil { abs(offset - headingOffset) < 1 })
        #expect(!window.isVisible)
        window.contentView = nil
    }

    /// The toolbar of a window gives the page a safe area. On macOS 26, a new
    /// page gets it after the page scrolls to the heading.
    @Test func `a heading stays below a toolbar that comes after the page`() async throws {
        navigator.open(Self.heading)
        try #require(try await waitUntil { offset > 100 })
        let headingOffset = offset

        window.contentView?.additionalSafeAreaInsets.top = 50

        #expect(try await waitUntil { abs(offset - (headingOffset - 50)) < 1 })
        window.contentView = nil
    }

    @Test func `the same topic with no heading goes to its start`() async throws {
        navigator.open(Self.heading)
        try #require(try await waitUntil { offset > 100 })

        navigator.open(HelpDestination(topicID: "light-the-lamp"))

        #expect(try await waitUntil { abs(offset) < 1 })
        window.contentView = nil
    }

    @Test func `an unknown heading shows the start of the topic`() async throws {
        navigator.open(HelpDestination(topicID: "light-the-lamp", anchor: "no-such-heading"))
        try await Task.sleep(for: .milliseconds(200))

        #expect(abs(offset) < 1)
        #expect(navigator.topic?.id == "light-the-lamp")
        window.contentView = nil
    }
}
