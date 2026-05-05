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

    /// Decode a Base64-encoded string. The variant determines the alphabet and
    /// the padding strictness.
    ///
    /// - Throws: ``Base64Error/invalidLength(_:)`` if the input length is wrong
    ///   for the variant; ``Base64Error/invalidCharacter(byte:atIndex:)`` on
    ///   any byte not in the variant's alphabet (or `=` outside trailing
    ///   padding); ``Base64Error/invalidPadding`` for malformed padding;
    ///   ``Base64Error/nonZeroTrailingBits`` if the final group's trailing bits
    ///   are non-zero (RFC 4648 §3.5 strict).
    public static func decode(_ string: String, variant: Variant = .standard) throws(Base64Error) -> [UInt8] {
        var input = Array(string.utf8)
        let urlSafe = variant.isURLSafe
        let padded = variant.isPadded

        // Strip and validate padding for the padded variants.
        // For unpadded variants, presence of '=' is an error.
        if padded {
            // Count and remove trailing '='. There can be 0, 1, or 2.
            var padCount = 0
            while padCount < 2 && input.last == 0x3D {
                input.removeLast()
                padCount += 1
            }
            if input.last == 0x3D {
                // 3+ padding chars
                throw .invalidPadding
            }
            // After stripping, the remaining length plus padCount must be
            // a multiple of 4.
            let totalLen = input.count + padCount
            if totalLen % 4 != 0 {
                throw .invalidLength(totalLen)
            }
            // mod-4 of stripped length must match expected based on padCount:
            //   padCount 0 → mod 0; 1 → mod 3; 2 → mod 2.
            let mod = input.count % 4
            switch padCount {
            case 0: if mod != 0 { throw .invalidLength(input.count) }
            case 1: if mod != 3 { throw .invalidPadding }
            case 2: if mod != 2 { throw .invalidPadding }
            default: throw .invalidPadding
            }
        } else {
            // No padding allowed; '=' is an invalid character.
            if let idx = input.firstIndex(of: 0x3D) {
                throw .invalidCharacter(byte: 0x3D, atIndex: idx)
            }
            // For no-padding variants, length mod 4 must be 0, 2, or 3.
            // (1 is impossible — 1 base64 char encodes only 6 bits, less than 1 byte.)
            if input.count % 4 == 1 {
                throw .invalidLength(input.count)
            }
        }

        var output: [UInt8] = []
        output.reserveCapacity((input.count * 3) / 4)

        var i = 0
        while i + 4 <= input.count {
            let n0 = try lookup(input[i],     atIndex: i,     urlSafe: urlSafe)
            let n1 = try lookup(input[i + 1], atIndex: i + 1, urlSafe: urlSafe)
            let n2 = try lookup(input[i + 2], atIndex: i + 2, urlSafe: urlSafe)
            let n3 = try lookup(input[i + 3], atIndex: i + 3, urlSafe: urlSafe)
            output.append((n0 << 2) | (n1 >> 4))
            output.append((n1 << 4) | (n2 >> 2))
            output.append((n2 << 6) | n3)
            i += 4
        }

        let remaining = input.count - i
        if remaining == 2 {
            let n0 = try lookup(input[i],     atIndex: i,     urlSafe: urlSafe)
            let n1 = try lookup(input[i + 1], atIndex: i + 1, urlSafe: urlSafe)
            // The high 4 bits of the byte encode value n0; the low 2 bits of n1
            // are required to be zero per RFC 4648 §3.5.
            if n1 & 0x0F != 0 {
                throw .nonZeroTrailingBits
            }
            output.append((n0 << 2) | (n1 >> 4))
        } else if remaining == 3 {
            let n0 = try lookup(input[i],     atIndex: i,     urlSafe: urlSafe)
            let n1 = try lookup(input[i + 1], atIndex: i + 1, urlSafe: urlSafe)
            let n2 = try lookup(input[i + 2], atIndex: i + 2, urlSafe: urlSafe)
            if n2 & 0x03 != 0 {
                throw .nonZeroTrailingBits
            }
            output.append((n0 << 2) | (n1 >> 4))
            output.append((n1 << 4) | (n2 >> 2))
        }

        return output
    }

    static func lookup(_ byte: UInt8, atIndex idx: Int, urlSafe: Bool) throws(Base64Error) -> UInt8 {
        guard let value = Base64Alphabet.decode(byte, urlSafe: urlSafe) else {
            throw .invalidCharacter(byte: byte, atIndex: idx)
        }
        return value
    }
}
