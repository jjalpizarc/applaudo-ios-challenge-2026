import SwiftUI

public struct ContentView: View {
    public init() {}

    public var body: some View {
        TabView {
            // MARK: - Tab 1: Cat Breeds
            NavigationStack {
                CatsFactory.makeListView()
            }
            .tabItem {
                Label("Cat Breeds", systemImage: "cat")
            }

            // MARK: - Tab 2: My Cats
            NavigationStack {
                MyCatsFactory.makeView()
            }
            .tabItem {
                Label("My Cats", systemImage: "pawprint.fill")
            }
        }
        .tint(AppTheme.Colors.primary)
    }
}

#Preview {
    ContentView()
}
