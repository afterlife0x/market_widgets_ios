#if os(iOS)
import Foundation
import SwiftUI
import WidgetKit

/// Provide one distinct kind per widget registered in the extension.
public protocol QuoteWidgetConfiguration {
    static var kind: String { get }
    static var appGroup: String { get }
    static var assetID: String { get }
}

/// A cache-only widget for one public market pair. The host chooses the
/// quote provider and must request a timeline reload after changing settings.
public struct QuoteWidget<Configuration: QuoteWidgetConfiguration>: Widget {
    public init() {}

    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: Configuration.kind, provider: Provider(
            appGroup: Configuration.appGroup, assetID: Configuration.assetID)) { entry in
            QuoteView(entry: entry)
                .containerBackground(for: .widget) {
                    Color(red: 0.06, green: 0.11, blue: 0.2)
                }
        }
        .configurationDisplayName("Market price")
        .description("A public price from the host app.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

private struct Entry: TimelineEntry {
    let date: Date
    let asset: MarketAsset?
    let currency: String
    let disabled: Bool
}

private struct Provider: TimelineProvider {
    let appGroup: String
    let assetID: String

    func placeholder(in context: Context) -> Entry {
        let now = Date()
        let example = MarketAsset(id: "example", symbol: "DEMO", price: 123.45,
                                  updatedAt: now.timeIntervalSince1970, failed: false)
        return Entry(date: now, asset: example, currency: "USD", disabled: false)
    }

    private func read(at date: Date) -> Entry {
        let snapshot = try? MarketSnapshotStore(appGroup: appGroup).read()
        return Entry(date: date, asset: snapshot?.visibleAssets.first { $0.id == assetID },
                     currency: snapshot?.fiat ?? "", disabled: snapshot?.mode == "disabled")
    }

    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        completion(context.isPreview ? placeholder(in: context) : read(at: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let entry = read(at: Date())
        var entries = [entry]
        // Schedule the stale label as its own entry. A refresh is discretionary
        // and WidgetKit may run the provider later than requested.
        if let asset = entry.asset, let time = asset.updatedAt, !asset.stale(at: entry.date) {
            entries.append(Entry(date: Date(timeIntervalSince1970: time + 900), asset: asset,
                                 currency: entry.currency, disabled: false))
        }
        completion(Timeline(entries: entries, policy: .after(entry.date.addingTimeInterval(900))))
    }
}

private struct QuoteView: View {
    let entry: Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let asset = entry.asset, let price = asset.price {
                Text(asset.symbol + " / " + entry.currency)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text(price, format: .number.precision(.significantDigits(1...7)))
                    .font(.title2.bold().monospacedDigit())
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                if asset.stale(at: entry.date) {
                    Label("Out of date", systemImage: "clock")
                        .foregroundStyle(.orange)
                        .font(.caption.weight(.medium))
                } else if let time = asset.updatedAt {
                    Text(Date(timeIntervalSince1970: time), style: .relative)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            } else if entry.disabled {
                Label("Prices off", systemImage: "eye.slash")
            } else {
                Label("Open the app for prices", systemImage: "arrow.up.forward.app")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(.white)
        .accessibilityElement(children: .combine)
    }
}
#endif
