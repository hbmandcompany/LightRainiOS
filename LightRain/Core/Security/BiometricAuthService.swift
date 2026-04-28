import Foundation
import LocalAuthentication

/// Gatekeeper for sensitive read-only views. Does not store secrets beyond LAContext evaluation.
actor BiometricAuthService {
    enum BiometricError: Error {
        case notAvailable
        case failed
        case cancelled
    }

    func authenticate(reason: String) async throws -> Bool {
        let context = LAContext()
        context.localizedCancelTitle = "Cancel"
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            throw BiometricError.notAvailable
        }
        return try await withCheckedThrowingContinuation { continuation in
            context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: reason
            ) { success, evalError in
                if let evalError = evalError as? LAError {
                    if evalError.code == .userCancel || evalError.code == .appCancel {
                        continuation.resume(throwing: BiometricError.cancelled)
                    } else {
                        continuation.resume(throwing: BiometricError.failed)
                    }
                    return
                }
                continuation.resume(returning: success)
            }
        }
    }

    /// Fallback when biometrics unavailable: allow access (auditor devices may not enroll Face ID).
    static func deviceSupportsBiometrics() -> Bool {
        let context = LAContext()
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
    }
}
