import SwiftUI

/// Single shared read-only API instance for the process. Replace with DI container if needed.
enum AppReadAPI {
    static let shared: ReadAPIService = MockReadAPIService()
}

private struct ReadAPIServiceKey: EnvironmentKey {
    static let defaultValue: ReadAPIService = AppReadAPI.shared
}

extension EnvironmentValues {
    var readAPIService: ReadAPIService {
        get { self[ReadAPIServiceKey.self] }
        set { self[ReadAPIServiceKey.self] = newValue }
    }
}
