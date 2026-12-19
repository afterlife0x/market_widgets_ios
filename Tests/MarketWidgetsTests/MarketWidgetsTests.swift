import Foundation
import MarketWidgets
import XCTest

final class MarketWidgetsTests: XCTestCase {
    private let quote = MarketAsset(id: "example", symbol: "EX", price: 99, updatedAt: 10_000,
                                    failed: false, change24h: 2, history: [95, 98, 99])

    private func testStore() throws -> MarketSnapshotStore {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        addTeardownBlock { try FileManager.default.removeItem(at: directory) }
        return MarketSnapshotStore(directory: directory)
    }

    private func snapshot(_ rows: [MarketAsset]) -> MarketSnapshot {
        MarketSnapshot(fiat: "USD", mode: "enabled", assets: rows)
    }

    func testFreshness() {
        XCTAssertFalse(quote.stale(at: Date(timeIntervalSince1970: 10_899)))
        XCTAssertTrue(quote.stale(at: Date(timeIntervalSince1970: 10_900)))
        XCTAssertTrue(quote.stale(at: Date(timeIntervalSince1970: 9_939)))
    }

    func testFailureRetainsQuoteWithoutChangingTime() throws {
        let store = try testStore()
        XCTAssertNil(try store.read())
        try store.publish(snapshot([quote]))
        let failed = MarketAsset(id: quote.id, symbol: quote.symbol, price: nil, updatedAt: nil, failed: true)
        let updated = try store.update(snapshot([failed]))
        let saved = try XCTUnwrap(updated.visibleAssets.first)
        XCTAssertEqual(saved.price, quote.price)
        XCTAssertEqual(saved.updatedAt, quote.updatedAt)
        XCTAssertEqual(saved.history, quote.history)
        XCTAssertTrue(saved.stale(at: Date(timeIntervalSince1970: 10_000)))
    }

    func testDisabledAndObsolete() throws {
        let store = try testStore()
        try store.publish(snapshot([quote]))
        try store.publish(MarketSnapshot(fiat: "EUR", mode: "disabled", assets: [quote]))
        XCTAssertEqual(try store.read()?.assets, [])
        XCTAssertThrowsError(try store.update(snapshot([quote]))) { error in
            XCTAssertEqual(error as? MarketStoreError, .obsoleteConfiguration)
        }
        XCTAssertEqual(try store.read()?.fiat, "EUR")
    }

    func testRejectedUpdatesPreserveLastGoodData() throws {
        let store = try testStore()
        let original = snapshot([quote])
        try store.publish(original)
        let prior = MarketAsset(id: quote.id, symbol: quote.symbol, price: 80, updatedAt: 1, failed: false)
        XCTAssertEqual(try store.update(snapshot([prior])), original)
        XCTAssertThrowsError(try store.publish(snapshot([quote, quote])))
        XCTAssertThrowsError(try store.publish(MarketSnapshot(version: 2, fiat: "USD", mode: "enabled", assets: [])))
        let invalid = MarketAsset(id: "example", symbol: "EX", price: .infinity, updatedAt: 1, failed: false)
        XCTAssertThrowsError(try store.update(snapshot([invalid])))
        XCTAssertEqual(try store.read(), original)
    }

    func testBoundedCatalogue() throws {
        let store = try testStore()
        let full = snapshot((0..<50).map {
            MarketAsset(id: String($0), symbol: "T", price: 1, updatedAt: 100, failed: false)
        })
        try store.publish(full)
        XCTAssertThrowsError(try store.update(snapshot([quote])))
        XCTAssertEqual(try store.read(), full)
    }
}
