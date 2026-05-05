// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Base64

@Suite("Base64.encode (standard alphabet)")
struct Base64EncodeTests {
    // RFC 4648 §10 vectors (also in base64ct's tests/standard.rs)
    @Test("RFC 4648 §10 vectors, standard padded")
    func rfc4648Standard() {
        let pairs: [(String, String)] = [
            ("",       ""),
            ("f",      "Zg=="),
            ("fo",     "Zm8="),
            ("foo",    "Zm9v"),
            ("foob",   "Zm9vYg=="),
            ("fooba",  "Zm9vYmE="),
            ("foobar", "Zm9vYmFy"),
        ]
        for (input, expected) in pairs {
            let bytes = Array(input.utf8)
            #expect(Base64.encode(bytes, variant: .standard) == expected)
        }
    }

    // From base64ct's tests/standard.rs TEST_VECTORS
    @Test("base64ct standard vectors: edge bytes 0xFF, 0xAD, etc.")
    func base64ctStandardVectors() {
        let pairs: [([UInt8], String)] = [
            ([],                                 ""),
            ([0x00],                             "AA=="),
            ([0x2A, 0x2A, 0x2A],                 "Kioq"),                       // "***"
            ([0x01, 0x02, 0x03, 0x04],           "AQIDBA=="),
            ([0xAD, 0xAD, 0xAD, 0xAD, 0xAD],     "ra2tra0="),
            ([0xFF, 0xEF, 0xFE, 0xFF, 0xEF, 0xFE], "/+/+/+/+"),
            ([0xFF, 0xFF, 0xFF, 0xFF, 0xFF],     "//////8="),
        ]
        for (bytes, expected) in pairs {
            #expect(Base64.encode(bytes, variant: .standard) == expected)
        }
    }

    @Test("default variant is .standard")
    func defaultVariantIsStandard() {
        let bytes: [UInt8] = [0x66, 0x6f, 0x6f]
        #expect(Base64.encode(bytes) == Base64.encode(bytes, variant: .standard))
    }

    @Test("accepts any Sequence<UInt8>, not just [UInt8]")
    func sequenceInput() {
        let arr = ContiguousArray<UInt8>([0x66, 0x6f, 0x6f])
        #expect(Base64.encode(arr, variant: .standard) == "Zm9v")
    }
}
