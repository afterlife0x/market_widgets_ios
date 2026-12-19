import Foundation
import MarketWidgets
import WidgetKit

// Invoke from an asynchronous host task. Replace the sample with a quote
// from your own provider and use an App Group shared by both targets.
func publishDemo(enabled: Bool) async throws {
    try await Task.detached(priority: .utility) {
        let store = try MarketSnapshotStore(appGroup: "group.example.quotes")
        let quote = MarketAsset(id: "demo", symbol: "DEMO", price: 123.45,
                                updatedAt: Date().timeIntervalSince1970, failed: false)
        let data = MarketSnapshot(fiat: "USD", mode: "enabled", assets: [quote])
        try store.publish(enabled ? data : .empty)
    }.value
    WidgetCenter.shared.reloadTimelines(ofKind: "ExampleQuote")
}
