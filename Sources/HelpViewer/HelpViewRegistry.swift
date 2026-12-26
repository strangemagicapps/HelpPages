import SwiftUI

/// The live views that an app shows in its help pages.
///
/// A page has a place for a view: a fenced code block with the info string
/// `help-view name`. The app registers a view for the name:
///
/// ```swift
/// var views = HelpViewRegistry()
/// views.register("lamp-preview") { LampView(isOn: true) }
/// ```
@MainActor
public struct HelpViewRegistry {
    private var makers: [String: () -> AnyView] = [:]

    /// Makes a registry with no views.
    nonisolated public init() {}

    /// Registers a view for a name. A second view for the same name replaces
    /// the first one.
    ///
    /// The page has a scroll view, so the view must have its own height.
    public mutating func register(_ name: String, @ViewBuilder view: @escaping () -> some View) {
        makers[name] = { AnyView(view()) }
    }

    /// The names that have a view.
    public var names: Set<String> { Set(makers.keys) }

    /// Makes the view for a name, or gives `nil` when the name has no view.
    func view(named name: String) -> AnyView? {
        makers[name]?()
    }
}
