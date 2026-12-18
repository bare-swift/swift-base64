# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [1.0.0] - 2026-12-18

First stable release under the bare-swift stability policy (docs/stability.md). The public API is unchanged from 0.1.0.

### Changed
- `Base64Error` is documented as non-frozen: later minor releases may add cases, so `switch` statements over it should include a `default:` case.
- CI now checks API stability against the latest tag on every pull request.
- Minimum toolchain raised to Swift 6.4 (`swift-tools-version: 6.4`), per [RFC-0044](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0044-swift-6.4-toolchain-floor.md). CI now builds and tests on Swift 6.4 on macOS and Linux. No source or API changes.

## [0.1.0] - 2026-05-05

### Added
- `Base64.encode(_:variant:)`, `Base64.decode(_:variant:)` — Base64 encode and decode parameterized over four variants: standard padded, standard no-padding, URL-safe padded, URL-safe no-padding (RFC 4648).
- `Base64.Variant` enum + helpers (`isPadded`, `isURLSafe`).
- `Base64.ConstantTime.encode(_:variant:)` and `Base64.ConstantTime.decode(_:variant:)` — variants for crypto contexts; processes the full input before reporting errors.
- `Base64Error` — typed error enum (`invalidLength`, `invalidCharacter`, `invalidPadding`, `nonZeroTrailingBits`).
- DocC documentation, full README example, NOTICE crediting upstream `base64` and `base64ct` Rust crates.
- Decoder is RFC 4648 §3.5 strict: rejects inputs with non-zero trailing bits in the final group.
