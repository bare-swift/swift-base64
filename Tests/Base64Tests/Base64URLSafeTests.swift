// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Base64

@Suite("Base64.encode (URL-safe and no-padding variants)")
struct Base64URLSafeTests {
    // The byte sequence 0xFF 0xEF 0xFE 0xFF 0xEF 0xFE produces "/+/+/+/+" in
    // standard and "_-_-_-_-" in URL-safe.
    @Test("URL-safe alphabet swaps + → - and / → _")
    func urlSafeAlphabet() {
        let bytes: [UInt8] = [0xFF, 0xEF, 0xFE, 0xFF, 0xEF, 0xFE]
        #expect(Base64.encode(bytes, variant: .standard) == "/+/+/+/+")
        #expect(Base64.encode(bytes, variant: .urlSafe) == "_-_-_-_-")
    }

    // From base64ct's tests/url.rs TEST_VECTORS (selected)
    @Test("base64ct URL-safe vectors")
    func base64ctURLSafeVectors() {
        let pairs: [([UInt8], String, String)] = [
            // (raw, b64-padded, b64-no-padding)
            ([],                   "",            ""),
            ([0x00],               "AA==",        "AA"),
            ([0x2A, 0x2A, 0x2A],   "Kioq",        "Kioq"),
            ([0xAD, 0xAD, 0xAD, 0xAD, 0xAD],   "ra2tra0=", "ra2tra0"),
        ]
        for (bytes, padded, noPadding) in pairs {
            #expect(Base64.encode(bytes, variant: .urlSafe) == padded)
            #expect(Base64.encode(bytes, variant: .urlSafeNoPadding) == noPadding)
        }
    }

    @Test("standardNoPadding strips trailing = chars")
    func standardNoPadding() {
        // "f" is 1 input byte → 2 base64 chars + 2 padding in standard
        #expect(Base64.encode(Array("f".utf8), variant: .standard) == "Zg==")
        #expect(Base64.encode(Array("f".utf8), variant: .standardNoPadding) == "Zg")

        // "fo" is 2 input bytes → 3 base64 chars + 1 padding in standard
        #expect(Base64.encode(Array("fo".utf8), variant: .standard) == "Zm8=")
        #expect(Base64.encode(Array("fo".utf8), variant: .standardNoPadding) == "Zm8")

        // "foo" is exactly 3 bytes → 4 chars, no padding either way
        #expect(Base64.encode(Array("foo".utf8), variant: .standard) == "Zm9v")
        #expect(Base64.encode(Array("foo".utf8), variant: .standardNoPadding) == "Zm9v")
    }

    @Test("urlSafeNoPadding combines URL alphabet + no padding (JWT-style)")
    func urlSafeNoPadding() {
        let bytes: [UInt8] = [0xFF, 0xEF]
        #expect(Base64.encode(bytes, variant: .standard) == "/+8=")
        #expect(Base64.encode(bytes, variant: .standardNoPadding) == "/+8")
        #expect(Base64.encode(bytes, variant: .urlSafe) == "_-8=")
        #expect(Base64.encode(bytes, variant: .urlSafeNoPadding) == "_-8")
    }
}
