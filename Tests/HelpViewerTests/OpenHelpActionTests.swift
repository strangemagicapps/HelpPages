import HelpContent
@testable import HelpViewer
import SwiftUI
import Testing

@MainActor
@Suite struct OpenHelpActionTests {
    private static let lamp = HelpDestination(topicID: "lamp")
    private static let cloth = HelpDestination(topicID: "lens", anchor: "use-a-cloth")

    /// Counts how many times the action asks for the window.
    private final class WindowRequests {
        var count = 0
    }

    private static func navigator(_ requests: WindowRequests) -> HelpNavigator {
        let navigator = HelpNavigator(book: HelpNavigatorTests.book())
        navigator.showWindow = { requests.count += 1 }
        return navigator
    }

    @Test func `the action opens the window at a page`() {
        let requests = WindowRequests()
        let navigator = Self.navigator(requests)

        navigator.openHelp(Self.lamp)

        #expect(navigator.destination == Self.lamp)
        #expect(requests.count == 1)
    }

    private struct ClothButton: HelpPlace {
        let destination = HelpDestination(topicID: "lens", anchor: "use-a-cloth")
    }

    @Test func `the action opens the window at a place of the app`() {
        let requests = WindowRequests()
        let navigator = Self.navigator(requests)

        navigator.openHelp(ClothButton())

        #expect(navigator.destination == Self.cloth)
        #expect(requests.count == 1)
    }

    @Test func `the action goes to a new heading when the window is open already`() {
        let requests = WindowRequests()
        let navigator = Self.navigator(requests)
        navigator.openHelp(Self.lamp)

        navigator.openHelp(Self.cloth)

        #expect(navigator.destination == Self.cloth)
        #expect(requests.count == 2)
        navigator.goBack()
        #expect(navigator.destination == Self.lamp)
    }

    @Test func `the action with no destination opens the home page`() {
        let requests = WindowRequests()
        let navigator = Self.navigator(requests)
        navigator.openHelp(Self.lamp)

        navigator.openHelp()

        #expect(navigator.destination == nil)
        #expect(requests.count == 2)
    }

    @Test func `the environment gives the action of the navigator`() {
        let requests = WindowRequests()
        let navigator = Self.navigator(requests)
        var environment = EnvironmentValues()
        environment.openHelp = navigator.openHelp

        environment.openHelp(Self.cloth)

        #expect(navigator.destination == Self.cloth)
    }

    @Test func `the same destination again is a new visit, but not a new place`() {
        let navigator = Self.navigator(WindowRequests())
        navigator.openHelp(Self.cloth)
        let visit = navigator.visit

        navigator.openHelp(Self.cloth)

        #expect(navigator.visit != visit)
        navigator.goBack()
        #expect(!navigator.canGoBack)
    }
}
