// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Base64

@Suite("Base64Error + Base64.Variant")
struct Base64ErrorTests {
    @Test("Base64Error is Sendable, Equatable, and Error")
    func errorConformances() {
        let a: Base64Error = .invalidLength(5)
        let b: Base64Error = .invalidLength(5)
        let c: Base64Error = .invalidLength(7)
        #expect(a == b)
        #expect(a != c)
        let _: any Error = a
        let _: any Sendable = a
    }

    @Test("invalidCharacter carries byte and index")
    func invalidCharacterPayload() {
        let err: Base64Error = .invalidCharacter(byte: 0x21, atIndex: 2)  // '!'
        if case .invalidCharacter(let byte, let idx) = err {
            #expect(byte == 0x21)
            #expect(idx == 2)
        } else {
            Issue.record("expected .invalidCharacter")
        }
    }

    @Test("Variant enum is Sendable + Equatable + has 4 expected cases")
    func variantConformances() {
        let s: Base64.Variant = .standard
        let snp: Base64.Variant = .standardNoPadding
        let u: Base64.Variant = .urlSafe
        let unp: Base64.Variant = .urlSafeNoPadding
        let allCases: [Base64.Variant] = [s, snp, u, unp]
        #expect(Set(allCases).count == 4)
        let _: any Sendable = s
    }
}
