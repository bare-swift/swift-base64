// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Internal Base64 alphabet primitives. Not part of the public API.
enum Base64Alphabet {
    /// 6-bit value (0...63) → ASCII byte for the standard alphabet.
    /// Index 0='A', 25='Z', 26='a', 51='z', 52='0', 61='9', 62='+', 63='/'.
    static let encodeStandard: [UInt8] = [
        0x41, 0x42, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48, 0x49, 0x4A, 0x4B, 0x4C, 0x4D,
        0x4E, 0x4F, 0x50, 0x51, 0x52, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59, 0x5A,
        0x61, 0x62, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68, 0x69, 0x6A, 0x6B, 0x6C, 0x6D,
        0x6E, 0x6F, 0x70, 0x71, 0x72, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78, 0x79, 0x7A,
        0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39,
        0x2B, 0x2F,
    ]

    /// 6-bit value → ASCII byte for the URL-safe alphabet (`-` and `_` instead
    /// of `+` and `/`).
    static let encodeURLSafe: [UInt8] = {
        var table = encodeStandard
        table[62] = 0x2D  // '-'
        table[63] = 0x5F  // '_'
        return table
    }()

    /// ASCII byte → 6-bit value for the standard alphabet, or `nil` if the
    /// byte is not in the standard alphabet.
    @inlinable
    static func decodeStandard(_ byte: UInt8) -> UInt8? {
        switch byte {
        case 0x41...0x5A: return byte &- 0x41                // 'A'-'Z' → 0-25
        case 0x61...0x7A: return byte &- 0x61 &+ 26          // 'a'-'z' → 26-51
        case 0x30...0x39: return byte &- 0x30 &+ 52          // '0'-'9' → 52-61
        case 0x2B:        return 62                          // '+'
        case 0x2F:        return 63                          // '/'
        default: return nil
        }
    }

    /// ASCII byte → 6-bit value for the URL-safe alphabet, or `nil` if the
    /// byte is not in the URL-safe alphabet.
    @inlinable
    static func decodeURLSafe(_ byte: UInt8) -> UInt8? {
        switch byte {
        case 0x41...0x5A: return byte &- 0x41
        case 0x61...0x7A: return byte &- 0x61 &+ 26
        case 0x30...0x39: return byte &- 0x30 &+ 52
        case 0x2D:        return 62                          // '-'
        case 0x5F:        return 63                          // '_'
        default: return nil
        }
    }

    /// Convenience: pick decode table by variant.
    @inlinable
    static func decode(_ byte: UInt8, urlSafe: Bool) -> UInt8? {
        urlSafe ? decodeURLSafe(byte) : decodeStandard(byte)
    }
}
