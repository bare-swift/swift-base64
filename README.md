# swift-base64

Sendable, Foundation-free Base64 encoding and decoding for Swift 6 — RFC 4648 standard and URL-safe alphabets, padded and unpadded, with constant-time variants for crypto contexts.

Part of the [bare-swift](https://github.com/bare-swift) ecosystem.

## Install

Add to your `Package.swift`:

```swift
.package(url: "https://github.com/bare-swift/swift-base64.git", from: "0.1.0")
```

Then depend on the `Base64` product:

```swift
.product(name: "Base64", package: "swift-base64")
```

## Usage

```swift
import Base64

let bytes: [UInt8] = [0x66, 0x6f, 0x6f, 0x62, 0x61, 0x72]   // "foobar"

// Standard alphabet, with padding (default)
print(Base64.encode(bytes))                                  // "Zm9vYmFy"

// URL-safe alphabet, no padding (the JWT/JWS variant)
print(Base64.encode(bytes, variant: .urlSafeNoPadding))      // "Zm9vYmFy"

// Decode auto-derives padding rules from the variant
let decoded = try Base64.decode("Zm9vYmFy")                  // [0x66, 0x6f, ...]

// Constant-time variants for crypto contexts
let token = Base64.ConstantTime.encode(bytes, variant: .urlSafeNoPadding)
let raw   = try Base64.ConstantTime.decode(token, variant: .urlSafeNoPadding)
```

Errors are typed: `Base64.decode` and `Base64.ConstantTime.decode` throw ``Base64Error``.

## Documentation

Full DocC documentation: <https://bare-swift.github.io/swift-base64/>

## Source

Translated from the Rust crates [`base64`](https://crates.io/crates/base64) and [`base64ct`](https://crates.io/crates/base64ct).

## License

Apache 2.0 with LLVM exception. See [LICENSE](./LICENSE) and [NOTICE](./NOTICE).
