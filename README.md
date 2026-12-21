# Market Widgets for iOS

MarketWidgets is a Swift package for sharing public price quotes between an iOS app and a WidgetKit extension. The host supplies the quotes and the App Group. The package includes a cache and a sample widget. This is a development preview.

The [Cake Wallet walkthrough](docs/cake-wallet.md) traces a quote from the integrated [afterlife0x fork](https://github.com/afterlife0x/cake_wallet/tree/main) to its Home Screen widgets.

## Try it locally

With Xcode selected and macOS 13 or later, run the following from the package root.

```sh
swift test
swift run QuoteDemo
bash tool/check-ios.sh
```

[QuoteDemo](Example/QuoteDemo/main.swift) uses a temporary directory to publish a synthetic price, read it as another client and turn display off. The final command compiles the iOS 17 module and type-checks the two example targets. A signed deployment is still required to exercise App Group permissions and WidgetKit scheduling.

## Add it to an iOS 17 app

1. Add this package to the host app and a Widget Extension target. Enable the same App Group in the signing settings of both targets.
2. Copy the [publisher](Example/HostApp/PublishQuote.swift) into the app. Copy the [widget bundle](Example/WidgetExtension/ExampleWidgets.swift) into the extension as its entry point. Register one `@main` per target.
3. Replace `group.example.quotes` in both files and keep the asset ID and widget kind identical. Choose a stable, public asset ID. Supply your own localized strings and quote provider.
4. Call `try await publishDemo(enabled: true)` from the example host. Add the market widget to the Home Screen, check the price and switch the demo off. The app requests a timeline reload after successful publication. WidgetKit decides when it is displayed.

## Cache contract

| Operation | Behavior |
|---|---|
| `publish` | Replaces the catalogue. For the same mode and fiat, preserves a newer quote over an older response. A pending nil price retains the existing quote. Failure retains its time and marks it stale. |
| `update` | Merges just the supplied assets under the same lock. Refuses a different fiat or mode and rejects updates beyond the capacity. |
| `read` | Reads a complete file and validates it. Returns nil before first use. Callers must handle protected, corrupt and unavailable storage. |
| `.empty` | Disables display. All stored rows are removed on publication. |

The file `market-v1.json` holds at most 50 unique asset IDs and 128 KiB. Prices are finite and positive when present. Dates use Unix seconds. A failed quote, absent price, absent timestamp, clock skew over one minute into the future or age of 15 minutes or more marks the quote stale. History contains at most 96 positive prices. `change24h` is expressed in percentage points.

The version-one modes are `enabled`, `torOnly` and `disabled`. Only the host contacts its provider. The host enforces transport policy and must cancel obsolete work, including a change back to an earlier policy while a request is pending. The [Cake Wallet reference](https://github.com/afterlife0x/cake_wallet/tree/main/ios/WidgetShared) adds provider-specific coordination and revision checks.

Use a background queue for writes. Writers share an advisory file lock with a short deadline. Handle `MarketStoreError.busy` with a bounded retry. Keep network calls outside a write. All writers must use the same directory and locking convention. Never store addresses, holdings, wallet names, private data or application credentials in this cache.
