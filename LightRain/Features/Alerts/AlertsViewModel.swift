import Foundation
import Observation

@MainActor
@Observable
final class AlertsViewModel {
    private let api: ReadAPIService
    private let watchlistKey = "lr_watchlist_v1"

    var alerts: [RiskAlert] = []
    var auditLog: [AuditLogEntry] = []
    var isLoading = false
    var auditSearch = ""
    var severityFilter: AlertSeverity?
    var watchlist: [WatchlistItem] = []

    init(api: ReadAPIService) {
        self.api = api
        loadWatchlist()
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            async let a = api.fetchAlertsFeed()
            async let u = api.fetchAuditLog(limit: 60)
            alerts = try await a
            auditLog = try await u
        } catch {
            alerts = []
            auditLog = []
        }
    }

    var filteredAlerts: [RiskAlert] {
        let base = alerts.filter { item in
            guard let severityFilter else { return true }
            return item.severity == severityFilter
        }
        return base.sorted { $0.firedAt > $1.firedAt }
    }

    var filteredAudit: [AuditLogEntry] {
        let q = auditSearch.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return auditLog }
        return auditLog.filter {
            $0.action.lowercased().contains(q)
                || $0.actor.lowercased().contains(q)
                || $0.context.lowercased().contains(q)
        }
    }

    func addToWatchlist(label: String, kind: WatchKind, id: String) {
        let item = WatchlistItem(id: id, label: label, kind: kind)
        watchlist.removeAll { $0.id == id }
        watchlist.insert(item, at: 0)
        saveWatchlist()
    }

    func removeFromWatchlist(_ item: WatchlistItem) {
        watchlist.removeAll { $0.id == item.id }
        saveWatchlist()
    }

    private func loadWatchlist() {
        guard let data = UserDefaults.standard.data(forKey: watchlistKey),
              let decoded = try? JSONDecoder().decode([WatchlistItem].self, from: data) else {
            watchlist = []
            return
        }
        watchlist = decoded
    }

    private func saveWatchlist() {
        guard let data = try? JSONEncoder().encode(watchlist) else { return }
        UserDefaults.standard.set(data, forKey: watchlistKey)
    }
}
