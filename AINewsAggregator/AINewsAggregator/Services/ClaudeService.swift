import Foundation

class ClaudeService {
    private let apiURL = "https://api.anthropic.com/v1/messages"

    func summarizeNews(articles: [Article], apiKey: String) async throws -> String {
        let articleTexts = articles.enumerated().map { index, article in
            """
            [\(index + 1)] \(article.title)
            Source: \(article.source.name)
            \(article.description ?? "No description available.")
            URL: \(article.url)
            """
        }.joined(separator: "\n\n")

        let userPrompt = """
        You are an AI news analyst. Below are the latest AI-related news articles \
        from the past 24 hours. Please provide:

        1. A concise executive summary (2-3 paragraphs) of the most important AI \
        developments from this batch.
        2. Key themes and trends you notice across the articles.
        3. Any particularly noteworthy or breaking developments worth paying \
        attention to.

        After your summary, include a "Sources" section listing every article as:
        - [Article Title](URL)

        Here are the articles:

        \(articleTexts)
        """

        let requestBody: [String: Any] = [
            "model": "claude-opus-4-6",
            "max_tokens": 4096,
            "messages": [
                ["role": "user", "content": userPrompt]
            ]
        ]

        guard let url = URL(string: apiURL) else {
            throw ClaudeAPIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.timeoutInterval = 120
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ClaudeAPIError.requestFailed
        }

        guard httpResponse.statusCode == 200 else {
            let errorBody = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw ClaudeAPIError.apiError(
                statusCode: httpResponse.statusCode,
                message: errorBody
            )
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = json["content"] as? [[String: Any]],
              let firstBlock = content.first,
              let text = firstBlock["text"] as? String else {
            throw ClaudeAPIError.invalidResponse
        }

        return text
    }
}

enum ClaudeAPIError: LocalizedError {
    case invalidURL
    case requestFailed
    case apiError(statusCode: Int, message: String)
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid Claude API URL."
        case .requestFailed:
            return "Failed to connect to the Claude API."
        case .apiError(let code, let message):
            return "Claude API error (\(code)): \(message)"
        case .invalidResponse:
            return "Could not parse the Claude API response."
        }
    }
}
