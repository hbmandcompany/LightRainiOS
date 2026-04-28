import Foundation

struct OracleDashboard: ReadModel, Identifiable {
    var id: String { "oracle-\(updatedAt.timeIntervalSince1970)" }
    var updatedAt: Date
    var globalIntegrityScore: Decimal
    var reconciliationStatus: ReconciliationStatus
    var attestations: [AttestationRecord]
    var auditTrail: [AuditTrailSignal]
}

enum ReconciliationStatus: String, ReadModel, Codable {
    case aligned
    case driftDetected
    case underReview
}

struct AttestationRecord: ReadModel, Identifiable {
    var id: String
    var eventType: String
    var confidence: Decimal
    var attestedAt: Date
    var anchorRef: String
}

struct AuditTrailSignal: ReadModel, Identifiable {
    var id: String
    var label: String
    var verified: Bool
    var cryptographicSignal: String
    var observedAt: Date
}
