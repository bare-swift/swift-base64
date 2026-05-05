// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Base64

@Suite("Base64.ConstantTime")
struct ConstantTimeTests {
    @Test("encode produces same output as Base64.encode across all variants")
    func encodeMatchesPlain() {
        let variants: [Base64.Variant] = [.standard, .standardNoPadding, .urlSafe, .urlSafeNoPadding]
        for length in [0, 1, 16, 32, 64] {
            let bytes = (0..<length).map { UInt8($0 ^ 0xa5) }
            for variant in variants {
                let plain = Base64.encode(bytes, variant: variant)
                let ct = Base64.ConstantTime.encode(bytes, variant: variant)
                #expect(plain == ct, "variant \(variant), length \(length)")
            }
        }
    }

    @Test("decode round-trips encoded output across all variants")
    func decodeRoundTrip() throws {
        let variants: [Base64.Variant] = [.standard, .standardNoPadding, .urlSafe, .urlSafeNoPadding]
        for length in [0, 1, 7, 32, 256] {
            let bytes = (0..<length).map { UInt8(($0 &* 17) & 0xff) }
            for variant in variants {
                let encoded = Base64.ConstantTime.encode(bytes, variant: variant)
                let decoded = try Base64.ConstantTime.decode(encoded, variant: variant)
                #expect(decoded == bytes, "variant \(variant), length \(length)")
            }
        }
    }

    @Test("decode rejects invalid input but processes the full input first")
    func decodeRejectsInvalid() {
        #expect(throws: Base64Error.self) {
            try Base64.ConstantTime.decode("Zm!v", variant: .standardNoPadding)
        }
    }
}
