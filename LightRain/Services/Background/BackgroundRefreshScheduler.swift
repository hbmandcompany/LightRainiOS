import Foundation
import BackgroundTasks
import UIKit

/// Schedules lightweight refresh of read models. No privileged operations.
enum BackgroundRefreshScheduler {
    static let taskIdentifier = "in.lightra.LightRain.refresh"

    static func register() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: taskIdentifier, using: nil) { task in
            handle(task: task as! BGAppRefreshTask)
        }
    }

    static func schedule() {
        let request = BGAppRefreshTaskRequest(identifier: taskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60)
        try? BGTaskScheduler.shared.submit(request)
    }

    private static func handle(task: BGAppRefreshTask) {
        schedule()
        let op = Task {
            // Hook: refresh caches via ReadAPIService from app container if needed.
            try? await Task.sleep(nanoseconds: 100_000_000)
            task.setTaskCompleted(success: true)
        }
        task.expirationHandler {
            op.cancel()
        }
    }
}
