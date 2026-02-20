import Foundation
import SwiftUI

@Observable
class NewsViewModel {
    var summary: String = ""
    var articles: [Article] = []
    var isLoading = false
    var errorMessage: String?
    var lastUpdated: Date?

    private let newsService = NewsAPIService()
    private let claudeService = ClaudeService()

    // API keys are stored in UserDefaults for simplicity.
    // For a production app, consider using Keychain instead.
    var newsAPIKey: String {
        get { UserDefaults.standard.string(forKey: "newsAPIKey") ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: "newsAPIKey") }
    }

    var claudeAPIKey: String {
        get { UserDefaults.standard.string(forKey: "claudeAPIKey") ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: "claudeAPIKey") }
    }

    var hasAPIKeys: Bool {
        !newsAPIKey.isEmpty && !claudeAPIKey.isEmpty
    }

    func generateSummary() async {
        guard hasAPIKeys else {
            errorMessage = "Please configure your API keys in Settings."
            return
        }

        isLoading = true
        errorMessage = nil

        do {
            articles = try await newsService.fetchAINews(apiKey: newsAPIKey)

            guard !articles.isEmpty else {
                errorMessage = "No AI news articles found in the past 24 hours."
                isLoading = false
                return
            }

            summary = try await claudeService.summarizeNews(
                articles: articles,
                apiKey: claudeAPIKey
            )
            lastUpdated = Date()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
