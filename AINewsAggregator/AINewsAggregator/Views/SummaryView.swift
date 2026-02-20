import SwiftUI

struct SummaryView: View {
    @Bindable var viewModel: NewsViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if viewModel.isLoading {
                        loadingState
                    } else if let error = viewModel.errorMessage {
                        errorState(error)
                    } else if viewModel.summary.isEmpty {
                        emptyState
                    } else {
                        summaryContent
                    }
                }
                .padding()
            }
            .navigationTitle("AI News")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        Task { await viewModel.generateSummary() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(viewModel.isLoading || !viewModel.hasAPIKeys)
                }
            }
            .safeAreaInset(edge: .bottom) {
                if viewModel.summary.isEmpty
                    && !viewModel.isLoading
                    && viewModel.errorMessage == nil {
                    generateButton
                }
            }
        }
    }

    // MARK: - Substates

    private var loadingState: some View {
        VStack(spacing: 12) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Fetching and summarizing AI news...")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }

    private func errorState(_ message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(.orange)
            Text(message)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button("Try Again") {
                Task { await viewModel.generateSummary() }
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "newspaper")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("Your AI News Briefing")
                .font(.title2)
                .fontWeight(.semibold)
            Text("Tap the button below to fetch and summarize the latest AI news from the past 24 hours.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
        .padding(.horizontal)
    }

    private var summaryContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let lastUpdated = viewModel.lastUpdated {
                Text("Updated \(lastUpdated.formatted(date: .abbreviated, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text(viewModel.summary)
                .font(.body)
                .textSelection(.enabled)

            if !viewModel.articles.isEmpty {
                Divider()
                    .padding(.vertical, 8)

                Text("Articles (\(viewModel.articles.count))")
                    .font(.headline)

                ForEach(viewModel.articles) { article in
                    ArticleRow(article: article)
                }
            }
        }
    }

    private var generateButton: some View {
        Button {
            Task { await viewModel.generateSummary() }
        } label: {
            Text("Generate Summary")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(viewModel.hasAPIKeys ? Color.accentColor : Color.gray)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .disabled(!viewModel.hasAPIKeys)
        .padding()
    }
}
