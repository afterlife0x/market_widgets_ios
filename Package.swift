// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MarketWidgets",
    platforms: [.iOS(.v17), .macOS(.v13)],
    products: [.library(name: "MarketWidgets", targets: ["MarketWidgets"])],
    targets: [
        .target(name: "MarketWidgets"),
        .executableTarget(name: "QuoteDemo", dependencies: ["MarketWidgets"], path: "Example/QuoteDemo"),
        .testTarget(name: "MarketWidgetsTests", dependencies: ["MarketWidgets"])
    ]
)
