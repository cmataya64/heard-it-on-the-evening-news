import SwiftUI

struct ContentView: View {
    @State private var viewModel = NewsViewModel()
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            SummaryView(viewModel: viewModel)
                .tabItem {
                    Label("Summary", systemImage: "newspaper")
                }
                .tag(0)

            SettingsView(viewModel: viewModel)
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(1)
        }
        .onAppear {
            if !viewModel.hasAPIKeys {
                selectedTab = 1
            }
        }
    }
}
