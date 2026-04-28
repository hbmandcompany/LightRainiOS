import Foundation

/// Read-only endpoints for the Lightra Read API. Replace with production URLs when available.
/// This target never constructs write URLs or mutation operations.
struct APIConfiguration: Sendable {
    var graphqlHTTPURL: URL
    var websocketURL: URL
    var readAPIBaseURL: URL

    static let productionPlaceholder = APIConfiguration(
        graphqlHTTPURL: URL(string: "https://read.lightra.in/graphql")!,
        websocketURL: URL(string: "wss://read.lightra.in/graphql")!,
        readAPIBaseURL: URL(string: "https://read.lightra.in")!
    )

    /// Development uses mock service; URLs still defined for integration testing.
    static let development = productionPlaceholder
}
