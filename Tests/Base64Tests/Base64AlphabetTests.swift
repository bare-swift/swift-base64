// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Base64

@Suite("Internal Base64Alphabet tables")
struct Base64AlphabetTests {
    @Test("standard encode table: index 0='A', 25='Z', 26='a', 51='z', 52='0', 61='9', 62='+', 63='/'")
    func standardEncode() {
        #expect(Base64Alphabet.encodeStandard[0] == 0x41)   // 'A'
        #expect(Base64Alphabet.encodeStandard[25] == 0x5A)  // 'Z'
        #expect(Base64Alphabet.encodeStandard[26] == 0x61)  // 'a'
        #expect(Base64Alphabet.encodeStandard[51] == 0x7A)  // 'z'
        #expect(Base64Alphabet.encodeStandard[52] == 0x30)  // '0'
        #expect(Base64Alphabet.encodeStandard[61] == 0x39)  // '9'
        #expect(Base64Alphabet.encodeStandard[62] == 0x2B)  // '+'
        #expect(Base64Alphabet.encodeStandard[63] == 0x2F)  // '/'
        #expect(Base64Alphabet.encodeStandard.count == 64)
    }

    @Test("URL-safe encode table differs from standard only at indices 62 and 63")
    func urlSafeEncode() {
        for i in 0..<62 {
            #expect(Base64Alphabet.encodeURLSafe[i] == Base64Alphabet.encodeStandard[i])
        }
        #expect(Base64Alphabet.encodeURLSafe[62] == 0x2D)   // '-'
        #expect(Base64Alphabet.encodeURLSafe[63] == 0x5F)   // '_'
    }

    @Test("standard decode table: 'A'→0, 'Z'→25, 'a'→26, 'z'→51, '0'→52, '9'→61, '+'→62, '/'→63")
    func standardDecode() {
        #expect(Base64Alphabet.decodeStandard(0x41) == 0)    // 'A'
        #expect(Base64Alphabet.decodeStandard(0x5A) == 25)
        #expect(Base64Alphabet.decodeStandard(0x61) == 26)
        #expect(Base64Alphabet.decodeStandard(0x7A) == 51)
        #expect(Base64Alphabet.decodeStandard(0x30) == 52)
        #expect(Base64Alphabet.decodeStandard(0x39) == 61)
        #expect(Base64Alphabet.decodeStandard(0x2B) == 62)
        #expect(Base64Alphabet.decodeStandard(0x2F) == 63)
        #expect(Base64Alphabet.decodeStandard(0x21) == nil) // '!'
        #expect(Base64Alphabet.decodeStandard(0x2D) == nil) // '-' is URL-safe only
        #expect(Base64Alphabet.decodeStandard(0x5F) == nil) // '_' is URL-safe only
    }

    @Test("URL-safe decode accepts '-' and '_', rejects '+' and '/'")
    func urlSafeDecode() {
        #expect(Base64Alphabet.decodeURLSafe(0x41) == 0)
        #expect(Base64Alphabet.decodeURLSafe(0x39) == 61)
        #expect(Base64Alphabet.decodeURLSafe(0x2D) == 62)   // '-'
        #expect(Base64Alphabet.decodeURLSafe(0x5F) == 63)   // '_'
        #expect(Base64Alphabet.decodeURLSafe(0x2B) == nil)  // '+' is standard-only
        #expect(Base64Alphabet.decodeURLSafe(0x2F) == nil)  // '/' is standard-only
    }
}
