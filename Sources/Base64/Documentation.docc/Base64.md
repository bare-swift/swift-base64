# ``Base64``

Sendable, Foundation-free Base64 encoding and decoding for Swift 6 — RFC 4648 standard and URL-safe alphabets, padded and unpadded, with constant-time variants for crypto contexts.

## Overview

`Base64` translates two Rust crates into a single small Swift module:

- General-purpose encode/decode parameterized over four variants (translated from `base64`).
- Constant-time encode/decode (translated from `base64ct`), suitable for handling secret material where the runtime should not branch on input bytes.

All public API is `Sendable`, accepts `some Sequence<UInt8>` for byte input, and uses Swift 6 typed throws (``Base64Error``) for error returns. No Foundation types appear in the public surface.

```swift
import Base64

let raw: [UInt8] = Array("foobar".utf8)
let encoded = Base64.encode(raw, variant: .urlSafeNoPadding)  // "Zm9vYmFy"
let decoded = try Base64.decode(encoded, variant: .urlSafeNoPadding)
```

## Topics

### Variants

- ``Base64/Variant``

### Encoding

- ``Base64/encode(_:variant:)``

### Decoding

- ``Base64/decode(_:variant:)``

### Constant-time variants

- ``Base64/ConstantTime``
- ``Base64/ConstantTime/encode(_:variant:)``
- ``Base64/ConstantTime/decode(_:variant:)``

### Errors

- ``Base64Error``
