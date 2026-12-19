# Contributing

Start with the [examples](README.md) and open a small pull request. Explain the host behavior, compatibility impact and tests. Include a regression test for behavior changes. Use synthetic data with no personal information. Follow [the reporting guide](SECURITY.md) for private issues.

## Local checks

With Xcode selected on macOS, run `swift test`, `swift run QuoteDemo` and `bash tool/check-ios.sh`. Test a signed app and extension on the same device before release.

## Review checklist

* Keep the public API independent of Cake Wallet and Cupcake.
* Document each change to stored data or protocol messages. Keep existing fixtures readable or include a versioned migration and rollback plan.
* Explain new dependencies and update lockfiles in the same patch. Check the licenses of redistributed code.
* Include platform and tool versions in your test report. Omit local paths, account identifiers and signing information.
