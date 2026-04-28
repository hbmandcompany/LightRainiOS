import Foundation
import Observation

@MainActor
@Observable
final class PortfolioViewModel {
    private let api: ReadAPIService
    private let cache = LocalJSONCache()

    var snapshot: PortfolioSnapshot?
    var isLoading = false
    var errorMessage: String?
    var searchText = ""

    init(api: ReadAPIService) {
        self.api = api
    }

    var filteredCreditPositions: [CreditPosition] {
        guard let snapshot else { return [] }
        return filterPositions(snapshot.creditPositions, query: searchText)
    }

    var filteredStrategies: [StrategyExposure] {
        guard let snapshot else { return [] }
        return filterStrategies(snapshot.strategyExposures, query: searchText)
    }

    var filteredExecutions: [ExecutionLog] {
        guard let snapshot else { return [] }
        return filterExecutions(snapshot.recentExecutions, query: searchText)
    }

    func load(initial: Bool = false) async {
        if initial, snapshot == nil, let cached = try? await cache.load(PortfolioSnapshot.self, key: CacheKey.portfolio) {
            snapshot = cached
        }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let next = try await api.fetchPortfolioSnapshot()
            snapshot = next
            try? await cache.save(next, key: CacheKey.portfolio)
        } catch {
            errorMessage = "Unable to refresh portfolio. Showing cached data if available."
        }
    }

    enum CacheKey {
        static let portfolio = "portfolio_snapshot"
    }

    private func filterPositions(_ items: [CreditPosition], query: String) -> [CreditPosition] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return items }
        return items.filter {
            $0.id.lowercased().contains(q)
                || $0.vaultLabel.lowercased().contains(q)
                || $0.collateralSymbol.lowercased().contains(q)
        }
    }

    private func filterStrategies(_ items: [StrategyExposure], query: String) -> [StrategyExposure] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return items }
        return items.filter {
            $0.id.lowercased().contains(q) || $0.name.lowercased().contains(q) || $0.book.lowercased().contains(q)
        }
    }

    private func filterExecutions(_ items: [ExecutionLog], query: String) -> [ExecutionLog] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return items }
        return items.filter {
            $0.type.lowercased().contains(q)
                || $0.txHash.lowercased().contains(q)
                || $0.venue.lowercased().contains(q)
        }
    }
}
