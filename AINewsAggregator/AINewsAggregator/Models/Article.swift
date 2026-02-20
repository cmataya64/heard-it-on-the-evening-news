import Foundation

struct Article: Identifiable, Codable {
    let id = UUID()
    let title: String
    let description: String?
    let url: String
    let source: Source
    let publishedAt: String
    let author: String?

    struct Source: Codable {
        let id: String?
        let name: String
    }

    enum CodingKeys: String, CodingKey {
        case title, description, url, source, publishedAt, author
    }
}

struct NewsAPIResponse: Codable {
    let status: String
    let totalResults: Int
    let articles: [Article]
}
