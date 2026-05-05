// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Sendable, Foundation-free Base64 encoding and decoding.
///
/// Encode and decode bytes using the standard or URL-safe alphabet (RFC 4648),
/// with or without `=` padding. A constant-time variant is available under
/// ``Base64/ConstantTime``.
public enum Base64: Sendable {
    /// Selects the alphabet and padding rule.
    public enum Variant: Sendable, Equatable, Hashable {
        /// RFC 4648 standard alphabet (`A-Za-z0-9+/`), with `=` padding.
        case standard
        /// RFC 4648 standard alphabet, without padding.
        case standardNoPadding
        /// RFC 4648 §5 URL-safe alphabet (`A-Za-z0-9-_`), with `=` padding.
        case urlSafe
        /// RFC 4648 §5 URL-safe alphabet, without padding (JWT-style).
        case urlSafeNoPadding

        /// Whether this variant emits `=` padding.
        @inlinable
        public var isPadded: Bool {
            switch self {
            case .standard, .urlSafe: return true
            case .standardNoPadding, .urlSafeNoPadding: return false
            }
        }

        /// Whether this variant uses the URL-safe alphabet.
        @inlinable
        public var isURLSafe: Bool {
            switch self {
            case .urlSafe, .urlSafeNoPadding: return true
            case .standard, .standardNoPadding: return false
            }
        }
    }

    /// Encode bytes as a Base64 string using the requested variant.
    public static func encode(_ bytes: some Sequence<UInt8>, variant: Variant = .standard) -> String {
        let table = variant.isURLSafe ? Base64Alphabet.encodeURLSafe : Base64Alphabet.encodeStandard
        let buffer = ContiguousArray(bytes)
        var ascii: [UInt8] = []
        // Each 3-byte block produces 4 ASCII bytes; partial blocks produce 2 or 3
        // ASCII bytes plus optional padding.
        ascii.reserveCapacity(((buffer.count + 2) / 3) * 4)

        var i = 0
        while i + 3 <= buffer.count {
            let b0 = buffer[i]
            let b1 = buffer[i + 1]
            let b2 = buffer[i + 2]
            ascii.append(table[Int(b0 >> 2)])
            ascii.append(table[Int(((b0 & 0x03) << 4) | (b1 >> 4))])
            ascii.append(table[Int(((b1 & 0x0F) << 2) | (b2 >> 6))])
            ascii.append(table[Int(b2 & 0x3F)])
            i += 3
        }

        let remaining = buffer.count - i
        if remaining == 1 {
            let b0 = buffer[i]
            ascii.append(table[Int(b0 >> 2)])
            ascii.append(table[Int((b0 & 0x03) << 4)])
            if variant.isPadded {
                ascii.append(0x3D)  // '='
                ascii.append(0x3D)
            }
        } else if remaining == 2 {
            let b0 = buffer[i]
            let b1 = buffer[i + 1]
            ascii.append(table[Int(b0 >> 2)])
            ascii.append(table[Int(((b0 & 0x03) << 4) | (b1 >> 4))])
            ascii.append(table[Int((b1 & 0x0F) << 2)])
            if variant.isPadded {
                ascii.append(0x3D)
            }
        }

        return String(decoding: ascii, as: UTF8.self)
    }
}
