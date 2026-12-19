import MarketWidgets
import SwiftUI
import WidgetKit

private enum ExampleQuote: QuoteWidgetConfiguration {
    static let kind = "ExampleQuote"
    static let appGroup = "group.example.quotes"
    static let assetID = "demo"
}

@main
struct ExampleWidgets: WidgetBundle {
    var body: some Widget {
        QuoteWidget<ExampleQuote>()
    }
}
