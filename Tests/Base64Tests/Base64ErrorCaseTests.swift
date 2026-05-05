// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Base64

@Suite("Base64.decode (error paths)")
struct Base64ErrorCaseTests {
    @Test("invalid character: '!' not in standard alphabet")
    func invalidCharacterStandard() {
        #expect(throws: Base64Error.invalidCharacter(byte: 0x21, atIndex: 2)) {
            try Base64.decode("Zm!v", variant: .standard)
        }
    }

    @Test("URL-safe specifically rejects '+' and '/'")
    func urlSafeRejectsStandardOnly() {
        // "Z+9v" contains '+' which is standard-alphabet only
        #expect(throws: Base64Error.self) {
            try Base64.decode("Z+9v", variant: .urlSafeNoPadding)
        }
    }

    @Test("invalid length: standard padded length not divisible by 4")
    func invalidLengthPadded() {
        // "Zg=" is length 3, not a multiple of 4
        #expect(throws: Base64Error.invalidLength(3)) {
            try Base64.decode("Zg=", variant: .standard)
        }
    }

    @Test("invalid length: no-padding mod 4 == 1")
    func invalidLengthNoPadding() {
        // 5 chars, mod 4 == 1, impossible
        #expect(throws: Base64Error.invalidLength(5)) {
            try Base64.decode("Zg9vY", variant: .standardNoPadding)
        }
    }

    @Test("padded variant rejects too many '=' chars")
    func tooMuchPadding() {
        #expect(throws: Base64Error.invalidPadding) {
            try Base64.decode("Z===", variant: .standard)
        }
    }

    @Test("no-padding variant rejects any '=' char")
    func paddingNotAllowed() {
        // "Zg=" with .standardNoPadding — '=' at index 2
        #expect(throws: Base64Error.invalidCharacter(byte: 0x3D, atIndex: 2)) {
            try Base64.decode("Zg=", variant: .standardNoPadding)
        }
    }

    @Test("non-zero trailing bits rejected (strict RFC 4648 §3.5)")
    func nonZeroTrailingBits() {
        // "ZE" decodes only if the trailing 4 bits of 'E' (which is value 4 = 0b000100)
        // are zero. 'E' has low 4 bits = 0100, non-zero.
        // Per the spec, encoder should always have set those to zero.
        #expect(throws: Base64Error.nonZeroTrailingBits) {
            try Base64.decode("ZE", variant: .standardNoPadding)
        }
    }
}
