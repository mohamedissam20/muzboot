import 'failure_abstract_class.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Cache / Local Storage Failures
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all cache and local-storage failures.
/// Covers SharedPreferences, Hive, SecureStorage, in-memory caches, etc.
class CacheFailure extends Failure {
  const CacheFailure(
    super.message, {
    super.code,
    super.originalException,
    super.stackTrace,
  });
}

/// Failed to read a value from the cache.
class CacheReadFailure extends CacheFailure {
  const CacheReadFailure([super.message = 'Failed to read from cache'])
    : super(code: 'CACHE_READ');
}

/// Failed to write a value to the cache.
class CacheWriteFailure extends CacheFailure {
  const CacheWriteFailure([super.message = 'Failed to write to cache'])
    : super(code: 'CACHE_WRITE');
}

/// The requested key was not found in the cache.
class CacheKeyNotFoundFailure extends CacheFailure {
  final String? key;
  const CacheKeyNotFoundFailure(
    this.key, [
    super.message = 'Key not found in cache',
  ]) : super(code: 'CACHE_KEY_NOT_FOUND');

  @override
  List<Object?> get props => [...super.props, key];
}

/// Failed to deserialize the cached value into the expected type.
class CacheParseFailure extends CacheFailure {
  const CacheParseFailure([super.message = 'Failed to parse cached data'])
    : super(code: 'CACHE_PARSE');
}

/// The cached entry has passed its time-to-live and is no longer valid.
class CacheExpiredFailure extends CacheFailure {
  const CacheExpiredFailure([super.message = 'Cached data has expired'])
    : super(code: 'CACHE_EXPIRED');
}

/// The cache was cleared due to size limits or memory pressure.
class CacheEvictionFailure extends CacheFailure {
  const CacheEvictionFailure([
    super.message = 'Cache was evicted due to memory pressure',
  ]) : super(code: 'CACHE_EVICTION');
}

/// The cache could not be initialised (e.g. box could not be opened).
class CacheInitFailure extends CacheFailure {
  const CacheInitFailure([super.message = 'Failed to initialize cache'])
    : super(code: 'CACHE_INIT');
}

/// The cache was corrupted and had to be cleared.
class CacheCorruptedFailure extends CacheFailure {
  const CacheCorruptedFailure([super.message = 'Cache data is corrupted'])
    : super(code: 'CACHE_CORRUPTED');
}

/// The cache storage is full and cannot accept new entries.
class CacheFullFailure extends CacheFailure {
  const CacheFullFailure([super.message = 'Cache storage is full'])
    : super(code: 'CACHE_FULL');
}

// ─────────────────────────────────────────────────────────────────────────────
// Backward-compatible alias
// ─────────────────────────────────────────────────────────────────────────────

/// @deprecated — use [CacheKeyNotFoundFailure] instead.
class KeyNotFoundFailure extends CacheKeyNotFoundFailure {
  const KeyNotFoundFailure([super.message]);
}
