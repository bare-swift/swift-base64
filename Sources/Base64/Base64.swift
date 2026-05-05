// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Sendable, Foundation-free Base64 encoding and decoding.
///
/// Encode and decode bytes using the standard or URL-safe alphabet (RFC 4648),
/// with or without `=` padding. A constant-time variant is available under
/// ``Base64/ConstantTime``.
public enum Base64: Sendable {}
