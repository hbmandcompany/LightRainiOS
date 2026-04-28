import Foundation
import Observation

@MainActor
@Observable
final class OracleViewModel {
    private let api: ReadAPIService
    var dashboard: OracleDashboard?
    var isLoading = false

    init(api: ReadAPIService) {
        self.api = api
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            dashboard = try await api.fetchOracleDashboard()
        } catch {
            dashboard = nil
        }
    }
}
