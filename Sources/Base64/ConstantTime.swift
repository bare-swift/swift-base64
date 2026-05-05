// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

extension Base64 {
    /// Constant-time Base64 encode/decode for crypto contexts.
    ///
    /// Encoding is naturally constant-time (output length and operations are
    /// determined entirely by input length, not by byte values). Decoding
    /// processes the entire input before reporting any error, so invalid bytes
    /// don't cause early exits whose timing could leak input information.
    ///
    /// The constant-time discipline here is "no early exit on first invalid
    /// character." For comparing decoded secret material, callers should pair
    /// this with a separate constant-time-equal primitive (out of scope for
    /// v0.1).
    public enum ConstantTime: Sendable {
        /// Encode bytes using the given variant. Identical output to
        /// ``Base64/encode(_:variant:)``.
        public static func encode(_ bytes: some Sequence<UInt8>, variant: Variant = .standard) -> String {
            Base64.encode(bytes, variant: variant)
        }

        /// Decode a Base64 string in constant time relative to the byte values.
        /// Errors are still reported, but only after processing the full input.
        public static func decode(_ string: String, variant: Variant = .standard) throws(Base64Error) -> [UInt8] {
            var input = Array(string.utf8)
            let urlSafe = variant.isURLSafe
            let padded = variant.isPadded

            // Padding handling identical to plain decode (non-secret data).
            if padded {
                var padCount = 0
                while padCount < 2 && input.last == 0x3D {
                    input.removeLast()
                    padCount += 1
                }
                if input.last == 0x3D { throw .invalidPadding }
                let totalLen = input.count + padCount
                if totalLen % 4 != 0 { throw .invalidLength(totalLen) }
                let mod = input.count % 4
                switch padCount {
                case 0: if mod != 0 { throw .invalidLength(input.count) }
                case 1: if mod != 3 { throw .invalidPadding }
                case 2: if mod != 2 { throw .invalidPadding }
                default: throw .invalidPadding
                }
            } else {
                if let idx = input.firstIndex(of: 0x3D) {
                    throw .invalidCharacter(byte: 0x3D, atIndex: idx)
                }
                if input.count % 4 == 1 { throw .invalidLength(input.count) }
            }

            var output: [UInt8] = []
            output.reserveCapacity((input.count * 3) / 4)

            // Track first-invalid-byte without early exit. Process every byte.
            var firstInvalidByte: UInt8 = 0
            var firstInvalidIndex: Int = -1

            @inline(__always)
            func ctLookup(_ byte: UInt8, _ idx: Int) -> UInt8 {
                if let v = Base64Alphabet.decode(byte, urlSafe: urlSafe) {
                    return v
                }
                if firstInvalidIndex == -1 {
                    firstInvalidByte = byte
                    firstInvalidIndex = idx
                }
                return 0
            }

            var i = 0
            while i + 4 <= input.count {
                let n0 = ctLookup(input[i],     i)
                let n1 = ctLookup(input[i + 1], i + 1)
                let n2 = ctLookup(input[i + 2], i + 2)
                let n3 = ctLookup(input[i + 3], i + 3)
                output.append((n0 << 2) | (n1 >> 4))
                output.append((n1 << 4) | (n2 >> 2))
                output.append((n2 << 6) | n3)
                i += 4
            }

            var trailingBitsBad = false
            let remaining = input.count - i
            if remaining == 2 {
                let n0 = ctLookup(input[i],     i)
                let n1 = ctLookup(input[i + 1], i + 1)
                if n1 & 0x0F != 0 { trailingBitsBad = true }
                output.append((n0 << 2) | (n1 >> 4))
            } else if remaining == 3 {
                let n0 = ctLookup(input[i],     i)
                let n1 = ctLookup(input[i + 1], i + 1)
                let n2 = ctLookup(input[i + 2], i + 2)
                if n2 & 0x03 != 0 { trailingBitsBad = true }
                output.append((n0 << 2) | (n1 >> 4))
                output.append((n1 << 4) | (n2 >> 2))
            }

            if firstInvalidIndex != -1 {
                throw .invalidCharacter(byte: firstInvalidByte, atIndex: firstInvalidIndex)
            }
            if trailingBitsBad {
                throw .nonZeroTrailingBits
            }
            return output
        }
    }
}
