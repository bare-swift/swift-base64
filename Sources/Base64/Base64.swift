// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Sendable, Foundation-free Base64 encoding and decoding.
///
/// Encode and decode bytes using the standard or URL-safe alphabet (RFC 4648),
/// with or without `=` padding. A constant-time variant is available under
/// ``Base64/ConstantTime``.
public enum Base64: Sendable {
    /// Selects the alphabet and padding rule.
    public enum Variant: Sendable, Equatable, Hashable {
        /// RFC 4648 standard alphabet (`A-Za-z0-9+/`), with `=` padding.
        case standard
        /// RFC 4648 standard alphabet, without padding.
        case standardNoPadding
        /// RFC 4648 §5 URL-safe alphabet (`A-Za-z0-9-_`), with `=` padding.
        case urlSafe
        /// RFC 4648 §5 URL-safe alphabet, without padding (JWT-style).
        case urlSafeNoPadding

        /// Whether this variant emits `=` padding.
        @inlinable
        public var isPadded: Bool {
            switch self {
            case .standard, .urlSafe: return true
            case .standardNoPadding, .urlSafeNoPadding: return false
            }
        }

        /// Whether this variant uses the URL-safe alphabet.
        @inlinable
        public var isURLSafe: Bool {
            switch self {
            case .urlSafe, .urlSafeNoPadding: return true
            case .standard, .standardNoPadding: return false
            }
        }
    }
}
