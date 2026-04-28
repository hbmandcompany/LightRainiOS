import Foundation

/// HTTP GraphQL client restricted to **query** documents only. Mutations and subscriptions
/// over HTTP are rejected before the network layer runs.
struct GraphQLReadClient: Sendable {
    struct ReadClientError: Error {
        let message: String
    }

    private let session: URLSession
    private let endpoint: URL

    init(session: URLSession = .shared, endpoint: URL) {
        self.session = session
        self.endpoint = endpoint
    }

    /// Executes a read-only GraphQL query. Throws if the document fails validation.
    func query(_ document: String, variables: [String: Any]? = nil) async throws -> Data {
        try Self.assertReadOnlyDocument(document)
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        var body: [String: Any] = ["query": document]
        if let variables {
            body["variables"] = variables
        }
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, (200 ... 299).contains(http.statusCode) else {
            throw ReadClientError(message: "GraphQL HTTP failure")
        }
        return data
    }

    /// Rejects mutation/subscription strings and suspicious patterns.
    static func assertReadOnlyDocument(_ document: String) throws {
        let trimmed = document.trimmingCharacters(in: .whitespacesAndNewlines)
        let lower = trimmed.lowercased()
        guard lower.hasPrefix("query") || lower.hasPrefix("{") else {
            throw ReadClientError(message: "Only anonymous or named `query` operations are permitted.")
        }
        let forbidden = ["mutation", "subscription"]
        for token in forbidden {
            // Word-boundary style check: avoid false positives inside field names if any
            if lower.range(of: "\\b\(token)\\b", options: .regularExpression) != nil {
                throw ReadClientError(message: "Document contains forbidden operation type: \(token)")
            }
        }
    }
}
