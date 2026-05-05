// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Base64

@Suite("Base64.decode (happy path)")
struct Base64DecodeTests {
    @Test("RFC 4648 §10 vectors, standard padded")
    func rfc4648Standard() throws {
        let pairs: [(String, String)] = [
            ("",         ""),
            ("Zg==",     "f"),
            ("Zm8=",     "fo"),
            ("Zm9v",     "foo"),
            ("Zm9vYg==", "foob"),
            ("Zm9vYmE=", "fooba"),
            ("Zm9vYmFy", "foobar"),
        ]
        for (encoded, expected) in pairs {
            let decoded = try Base64.decode(encoded, variant: .standard)
            #expect(decoded == Array(expected.utf8))
        }
    }

    @Test("standardNoPadding accepts unpadded forms")
    func noPaddingDecode() throws {
        let pairs: [(String, String)] = [
            ("Zg",       "f"),
            ("Zm8",      "fo"),
            ("Zm9v",     "foo"),
            ("Zm9vYg",   "foob"),
            ("Zm9vYmE",  "fooba"),
            ("Zm9vYmFy", "foobar"),
        ]
        for (encoded, expected) in pairs {
            let decoded = try Base64.decode(encoded, variant: .standardNoPadding)
            #expect(decoded == Array(expected.utf8))
        }
    }

    @Test("URL-safe decode accepts - and _")
    func urlSafeDecode() throws {
        let bytes: [UInt8] = [0xFF, 0xEF, 0xFE, 0xFF, 0xEF, 0xFE]
        #expect(try Base64.decode("_-_-_-_-", variant: .urlSafe) == bytes)
        #expect(try Base64.decode("_-_-_-_-", variant: .urlSafeNoPadding) == bytes)
    }

    @Test("default variant decodes standard padded")
    func defaultVariant() throws {
        #expect(try Base64.decode("Zm9v") == [0x66, 0x6f, 0x6f])
    }

    @Test("base64ct standard decode vectors")
    func base64ctVectors() throws {
        let pairs: [(String, [UInt8])] = [
            ("AA==",          [0x00]),
            ("Kioq",          [0x2A, 0x2A, 0x2A]),
            ("AQIDBA==",      [0x01, 0x02, 0x03, 0x04]),
            ("ra2tra0=",      [0xAD, 0xAD, 0xAD, 0xAD, 0xAD]),
            ("/+/+/+/+",      [0xFF, 0xEF, 0xFE, 0xFF, 0xEF, 0xFE]),
            ("//////8=",      [0xFF, 0xFF, 0xFF, 0xFF, 0xFF]),
        ]
        for (encoded, expected) in pairs {
            #expect(try Base64.decode(encoded, variant: .standard) == expected)
        }
    }
}
