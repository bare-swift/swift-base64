# Test-parity exceptions

Per [RFC-0002](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0002-test-parity-policy.md), this file documents why some upstream test cases are not extracted as fixtures.

## Source: `base64` (Rust crate)

The `base64` crate's primary tests in `tests/tests.rs` are property tests that
generate random byte sequences and round-trip them. RFC-0002 says generator-driven
tests don't extract; the Swift package writes its own equivalents (see
`Base64RoundTripTests.swift`).

The Swift package additionally runs RFC 4648 §10 standard test vectors (a small
fixed set) directly translated from `base64ct`'s `tests/standard.rs` and
`tests/url.rs` `TEST_VECTORS` arrays.

## Source: `base64ct` (Rust crate)

`base64ct`'s tests live in `tests/standard.rs`, `tests/url.rs`, etc., as inline
`#[test]` cases driven from `TEST_VECTORS` constants. The Swift translation
embeds those vectors directly in `Base64EncodeTests.swift` and
`Base64URLSafeTests.swift`. Every assertion in the Rust tests has a Swift
counterpart.

## Refresh

When either upstream crate releases a new minor version, re-read the test
vectors and add Swift equivalents for any new cases. Record the source commit
hash in this file when refreshing:

- `base64`: tracked at upstream commit (record at next refresh)
- `base64ct`: tracked at upstream commit (record at next refresh)
