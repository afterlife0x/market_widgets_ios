import Foundation
import MarketWidgets

let temp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
try FileManager.default.createDirectory(at: temp, withIntermediateDirectories: false)
defer { try? FileManager.default.removeItem(at: temp) }

let publisher = MarketSnapshotStore(directory: temp)
let quote = MarketAsset(id: "demo", symbol: "DEMO", price: 123.45,
                        updatedAt: Date().timeIntervalSince1970, failed: false)
try publisher.publish(MarketSnapshot(fiat: "USD", mode: "enabled", assets: [quote]))

let reader = MarketSnapshotStore(directory: temp)
guard let snapshot = try reader.read(), let first = snapshot.visibleAssets.first,
      let price = first.price else { fatalError("Missing quote") }
print("\(first.symbol) / \(snapshot.fiat) \(price)")

try publisher.publish(.empty)
let hidden = try reader.read()
precondition(hidden?.visibleAssets.isEmpty == true)
print("PASS market widget demo")
