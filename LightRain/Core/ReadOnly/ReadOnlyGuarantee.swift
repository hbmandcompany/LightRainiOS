import Foundation

// MARK: - Read-only architectural guarantee (LightRain / Lightra Read API)
//
// LightRain is a STRICTLY READ-ONLY observability surface for the Lightra protocol
// (https://www.lightra.in), operated by Hated By Many LLC.
//
// Non-negotiable properties enforced across this codebase:
// 1. No wallet connectors, no transaction signing, no message signing for execution.
// 2. No HTTP verbs or GraphQL operation types that mutate server or chain state.
// 3. No feature flags, remote config toggles, or latent code paths that could enable writes.
// 4. WebSocket usage is limited to subscription of read replicas / broadcast channels only.
//
// The networking layer is physically segregated: only `GraphQLReadClient` and
// `WebSocketReadClient` exist for API I/O, and both reject mutations at compile time
// (typed entry points) and runtime (string validation for GraphQL documents).

/// Namespace for documentation and static assertions only.
enum ReadOnlyArchitecture {
    /// Human-readable charter string embedded in diagnostics and exports.
    static let charter = """
    LightRain v1 — Read-only observability for Lightra. \
    No execution, no custody, no state mutation. \
    Operator: Hated By Many LLC. Domain: https://www.lightra.in
    """

    /// Called once at launch to record intent in logs (no side effects on remote systems).
    static func assertCharterAcknowledged() {
        #if DEBUG
        precondition(
            charter.contains("Read-only"),
            "Charter must remain explicit about read-only posture."
        )
        #endif
    }
}

/// Marker protocol: types that may cross the UI boundary from the Read API.
/// There is no corresponding `WritablePortfolioPayload` or execution DTO in this target.
protocol ReadModel: Sendable, Codable {}
