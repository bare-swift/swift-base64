// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Errors thrown by ``Base64`` decoding functions.
///
/// This enum is not frozen: a later minor release may add cases. Include a
/// `default:` case when you `switch` over it.
public enum Base64Error: Error, Equatable, Sendable {
    /// The input length isn't valid for the variant. For padded variants the
    /// length must be a multiple of 4 (after counting padding); for no-padding
    /// variants the length must produce a whole number of output bytes
    /// (length mod 4 cannot be 1).
    case invalidLength(Int)

    /// The input contained a character not in the alphabet for the requested
    /// variant. The associated values are the raw ASCII byte and its zero-based
    /// index in the input.
    case invalidCharacter(byte: UInt8, atIndex: Int)

    /// The input had malformed `=` padding (e.g., `=` not at end, more than 2
    /// `=` chars, or `=` present when a no-padding variant was requested).
    case invalidPadding

    /// The trailing bits of the last group are non-zero. Per RFC 4648 §3.5, a
    /// strict decoder rejects such inputs because the encoder should always
    /// have set those bits to zero. Encountered most often when consumers
    /// concatenate / truncate Base64 strings carelessly.
    case nonZeroTrailingBits
}
