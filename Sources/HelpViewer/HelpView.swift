import HelpContent
import SwiftUI

/// The contents of a help window: the topics in a sidebar, and a page.
public struct HelpView: View {
    @Bindable private var navigator: HelpNavigator

    public init(navigator: HelpNavigator) {
        self.navigator = navigator
    }

    public var body: some View {
        NavigationSplitView {
            HelpSidebar(navigator: navigator)
                .navigationSplitViewColumnWidth(min: 180, ideal: 220)
        } detail: {
            HelpDetail(navigator: navigator)
                .navigationTitle(navigator.topic?.title ?? navigator.book.title)
                .toolbar { HelpToolbar(navigator: navigator) }
        }
        .searchable(text: $navigator.searchText, prompt: Text("Search Help", bundle: #bundle))
        .environment(\.openURL, OpenURLAction { url in
            switch LinkTarget(url) {
            case .page(let destination):
                navigator.open(destination)
                return .handled
            case .website:
                return .systemAction
            case nil:
                return .discarded
            }
        })
    }
}
