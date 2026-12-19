#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
args=(-target arm64-apple-ios17.0 -parse-as-library -warnings-as-errors -module-cache-path "$work/modules")
xcrun -sdk iphoneos swiftc "${args[@]}" -emit-module -module-name MarketWidgets \
  Sources/MarketWidgets/*.swift -emit-module-path "$work/MarketWidgets.swiftmodule"
xcrun -sdk iphoneos swiftc "${args[@]}" -typecheck -I "$work" \
  Example/WidgetExtension/*.swift Example/HostApp/*.swift
echo 'PASS iOS module, app publisher and WidgetKit extension'
