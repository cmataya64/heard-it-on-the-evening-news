import Foundation

class NewsAPIService {
    private let baseURL = "https://newsapi.org/v2/everything"

    func fetchAINews(apiKey: String) async throws -> [Article] {
        let query = "artificial intelligence OR AI OR machine learning OR LLM OR GPT OR Claude OR OpenAI OR Anthropic"
        guard let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            throw NewsAPIError.invalidURL
        }

        let yesterday = Calendar.current.date(byAdding: .hour, value: -24, to: Date())!
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        let fromDate = formatter.string(from: yesterday)

        let urlString = "\(baseURL)?q=\(encodedQuery)&from=\(fromDate)&sortBy=publishedAt&language=en&pageSize=20&apiKey=\(apiKey)"

        guard let url = URL(string: urlString) else {
            throw NewsAPIError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NewsAPIError.requestFailed("No HTTP response received.")
        }

        guard httpResponse.statusCode == 200 else {
            let body = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw NewsAPIError.requestFailed("Status \(httpResponse.statusCode): \(body)")
        }

        let decoder = JSONDecoder()
        let apiResponse = try decoder.decode(NewsAPIResponse.self, from: data)
        return apiResponse.articles
    }
}

enum NewsAPIError: LocalizedError {
    case invalidURL
    case requestFailed(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Failed to construct the NewsAPI request URL."
        case .requestFailed(let detail):
            return "NewsAPI request failed: \(detail)"
        }
    }
}
