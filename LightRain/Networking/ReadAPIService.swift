import Foundation

/// Aggregates read-only fetches. No methods accept execution intents.
protocol ReadAPIService: Sendable {
    func fetchPortfolioSnapshot() async throws -> PortfolioSnapshot
    func fetchAnalyticsDashboard() async throws -> AnalyticsDashboard
    func fetchOracleDashboard() async throws -> OracleDashboard
    func fetchAlertsFeed() async throws -> [RiskAlert]
    func fetchAuditLog(limit: Int) async throws -> [AuditLogEntry]
}
