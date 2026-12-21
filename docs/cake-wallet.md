# Market widgets in Cake Wallet

The [afterlife0x Cake Wallet fork](https://github.com/afterlife0x/cake_wallet/tree/integration/all) uses the shared snapshot model in its **Crypto price** and **Crypto watchlist** widgets. The complete app example is on `integration/all`. It includes Cake Wallet's own price service, Flutter bridge and widget views.

## Follow a quote to the Home Screen

```mermaid
flowchart LR
    A["Cake Wallet: fiat and price settings"] --> B["App publishes a market snapshot"]
    B --> C["App Group: market-v1.json"]
    C --> D["WidgetKit: Crypto price or Crypto watchlist"]
    D --> E["Home Screen: selected asset and fiat"]
```

1. On iOS 17 or later, install a reference build whose app and widget are both signed for the same App Group. Open Cake Wallet and enable **Fiat API** under **Settings → Connection and sync**.
2. Add **Crypto price** to the Home Screen. Edit the widget to select an asset. Add **Crypto watchlist** to see several assets side by side.
3. Change **Settings → Display → Currency** in Cake Wallet and check the widget after WidgetKit schedules a refresh. The displayed quote and currency should describe the same snapshot. Try **Tor only**, then **Disabled** in **Fiat API**. In disabled mode, check that quotes disappear after refresh.
4. Tap a widget with the app locked and check that Cake Wallet's usual authentication still applies before the market screen opens.

The diagram follows the cache path from the source. When enabled, the Cake Wallet extension can also refresh from the price service directly. A signed installation is required to verify the shared container and the widget on a physical device.

## Read the integration

| What to follow | Source |
|---|---|
| Settings changes and publication from Flutter | [MarketWidgetSync](https://github.com/afterlife0x/cake_wallet/blob/integration/all/lib/reactions/market_widget_sync.dart) |
| App Group storage and Cake Wallet's price provider | [Shared Swift sources](https://github.com/afterlife0x/cake_wallet/tree/integration/all/ios/WidgetShared) |
| Widget configuration, entitlements and device checks | [Cake Wallet widget extension](https://github.com/afterlife0x/cake_wallet/tree/integration/all/ios/CakeWidgets) |

Use the [standalone publisher](../Example/HostApp/PublishQuote.swift) and [sample widget](../Example/WidgetExtension/ExampleWidgets.swift) for a small example with a synthetic quote. The shared cache is for public quotes. Keep wallets, holdings and credentials out of its records.
