// This file is kept for backward compatibility.
// KeyNotFoundFailure has been moved to cache_failures.dart as CacheKeyNotFoundFailure.
// Import from 'failures.dart' barrel file instead.

export 'cache_failures.dart' show KeyNotFoundFailure, CacheKeyNotFoundFailure;

// ─────────────────────────────────────────────────────────────────────────────
// Custom Exception (for throwing in data layer)
// ─────────────────────────────────────────────────────────────────────────────

class KeyNotFoundException implements Exception {
  final String message;
  const KeyNotFoundException([this.message = 'Key not found']);

  @override
  String toString() => 'KeyNotFoundException: $message';
}