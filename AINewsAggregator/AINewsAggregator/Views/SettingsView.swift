import SwiftUI

struct SettingsView: View {
    @Bindable var viewModel: NewsViewModel
    @State private var newsKey: String = ""
    @State private var claudeKey: String = ""
    @State private var showingSaved = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField("NewsAPI Key", text: $newsKey)
                        .textContentType(.none)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                } header: {
                    Text("NewsAPI")
                } footer: {
                    Text("Get a free API key at newsapi.org")
                }

                Section {
                    SecureField("Anthropic API Key", text: $claudeKey)
                        .textContentType(.none)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                } header: {
                    Text("Claude API")
                } footer: {
                    Text("Get your API key at console.anthropic.com")
                }

                Section {
                    Button("Save Keys") {
                        viewModel.newsAPIKey = newsKey
                        viewModel.claudeAPIKey = claudeKey
                        showingSaved = true
                    }
                    .disabled(newsKey.isEmpty || claudeKey.isEmpty)
                }

                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("How it works", systemImage: "info.circle")
                            .font(.headline)
                        Text("1. Enter your API keys above")
                        Text("2. Go to the Summary tab")
                        Text("3. Tap \"Generate Summary\"")
                        Text("4. The app fetches AI news from the past 24 hours and uses Claude to create a concise briefing with links")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                newsKey = viewModel.newsAPIKey
                claudeKey = viewModel.claudeAPIKey
            }
            .alert("Keys Saved", isPresented: $showingSaved) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Your API keys have been saved. Head to the Summary tab to generate your AI news briefing.")
            }
        }
    }
}
