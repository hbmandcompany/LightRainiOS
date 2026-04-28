import Foundation

struct RiskAlert: ReadModel, Identifiable {
    var id: String
    var severity: AlertSeverity
    var title: String
    var detail: String
    var firedAt: Date
    var relatedEntityId: String?
}

enum AlertSeverity: String, ReadModel, Codable {
    case info
    case warning
    case critical
}

struct AuditLogEntry: ReadModel, Identifiable {
    var id: String
    var timestamp: Date
    var actor: String
    var action: String
    var context: String
}

struct WatchlistItem: Identifiable, Codable, Hashable {
    var id: String
    var label: String
    var kind: WatchKind
}

enum WatchKind: String, ReadModel, Codable {
    case strategy
    case position
    case asset
}
