import Foundation

/// Read-only WebSocket listener. Sends only connection-level frames and optional
/// subscription payloads that are validated as non-mutating in the Read API contract.
actor WebSocketReadClient {
    enum State: Sendable {
        case disconnected
        case connecting
        case connected
    }

    private var task: URLSessionWebSocketTask?
    private var state: State = .disconnected
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func connect(url: URL) {
        disconnect()
        state = .connecting
        let webSocketTask = session.webSocketTask(with: url)
        task = webSocketTask
        webSocketTask.resume()
        state = .connected
    }

    func disconnect() {
        task?.cancel(with: .goingAway, reason: nil)
        task = nil
        state = .disconnected
    }

    /// Sends a JSON **subscribe** message only if payload passes read-only heuristics.
    func sendReadSubscription(json: String) throws {
        let lower = json.lowercased()
        if lower.contains("mutation") {
            throw GraphQLReadClient.ReadClientError(message: "WebSocket payload rejected: mutation")
        }
        guard let data = json.data(using: .utf8),
              let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw GraphQLReadClient.ReadClientError(message: "Invalid JSON")
        }
        if let type = obj["type"] as? String, type.lowercased() == "mutation" {
            throw GraphQLReadClient.ReadClientError(message: "Forbidden message type")
        }
        let msg = URLSessionWebSocketTask.Message.string(json)
        guard let task else {
            throw GraphQLReadClient.ReadClientError(message: "Socket not connected")
        }
        task.send(msg) { _ in }
    }

    func receive() async throws -> URLSessionWebSocketTask.Message {
        guard let task else {
            throw GraphQLReadClient.ReadClientError(message: "Socket not connected")
        }
        return try await task.receive()
    }
}
