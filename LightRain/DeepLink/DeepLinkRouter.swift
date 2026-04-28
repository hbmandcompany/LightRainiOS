import Foundation
import SwiftUI

/// Handles `lightrain://` URLs for tx hashes and strategy identifiers. Opens system Safari to BaseScan for txs.
enum DeepLinkRouter {
    enum Destination: Hashable {
        case transaction(hash: String)
        case strategy(id: String)
        case position(id: String)
    }

    static func parse(url: URL) -> Destination? {
        guard let scheme = url.scheme?.lowercased(), scheme == "lightrain" else { return nil }
        let host = url.host?.lowercased() ?? ""
        let path = url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let parts = path.split(separator: "/").map(String.init)
        switch host {
        case "tx":
            if let hash = parts.first { return .transaction(hash: hash) }
            return nil
        case "strategy":
            if let id = parts.first { return .strategy(id: id) }
            return nil
        case "position":
            if let id = parts.first { return .position(id: id) }
            return nil
        default:
            if host == "transaction", let hash = parts.first { return .transaction(hash: hash) }
            return nil
        }
    }

    static func basescanURL(forTx hash: String) -> URL {
        let trimmed = hash.hasPrefix("0x") ? hash : "0x\(hash)"
        return URL(string: "https://basescan.org/tx/\(trimmed)")!
    }
}
