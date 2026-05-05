// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Base64

@Suite("Base64 round-trip")
struct Base64RoundTripTests {
    @Test("encode → decode is identity across all 4 variants and many lengths")
    func roundTripAllVariants() throws {
        let variants: [Base64.Variant] = [.standard, .standardNoPadding, .urlSafe, .urlSafeNoPadding]
        let lengths = [0, 1, 2, 3, 4, 5, 7, 16, 17, 64, 1023, 1024]
        for variant in variants {
            for length in lengths {
                var bytes: [UInt8] = []
                bytes.reserveCapacity(length)
                for i in 0..<length {
                    bytes.append(UInt8(truncatingIfNeeded: i &* 0x9e3779b1))
                }
                let encoded = Base64.encode(bytes, variant: variant)
                let decoded = try Base64.decode(encoded, variant: variant)
                #expect(decoded == bytes, "variant \(variant), length \(length)")
            }
        }
    }

    @Test("encoded length matches RFC 4648 formula for all variants")
    func encodedLengthFormula() {
        for byteLen in 0...32 {
            let bytes = Array(repeating: UInt8(0xA5), count: byteLen)

            // Padded: 4 * ceil(N/3)
            let paddedLen = 4 * ((byteLen + 2) / 3)
            #expect(Base64.encode(bytes, variant: .standard).count == paddedLen)
            #expect(Base64.encode(bytes, variant: .urlSafe).count == paddedLen)

            // Unpadded: ceil(N * 4 / 3) — i.e., (N*8 + 5) / 6
            let unpadded = byteLen == 0 ? 0 : (byteLen * 8 + 5) / 6
            #expect(Base64.encode(bytes, variant: .standardNoPadding).count == unpadded)
            #expect(Base64.encode(bytes, variant: .urlSafeNoPadding).count == unpadded)
        }
    }
}
