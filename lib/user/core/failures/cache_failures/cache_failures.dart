import 'package:shopping/user/core/error/app_error.dart';

abstract class CacheFailure extends AppError {
  const CacheFailure({
    required super.message,
    required super.type,
    super.code,
    required super.raw,
    required super.stackTrace,
    required super.errorCategory,
  });
}

class CacheReadFailure extends CacheFailure {
  const CacheReadFailure({
    super.message = 'Failed to read from cache',
    super.type = 'CACHE_READ',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class CacheWriteFailure extends CacheFailure {
  const CacheWriteFailure({
    super.message = 'Failed to write to cache',
    super.type = 'CACHE_WRITE',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class CacheKeyNotFoundFailure extends CacheFailure {
  final String? key;
  const CacheKeyNotFoundFailure({
    String? keyOrMessage,
    String? message,
    super.raw,
    super.stackTrace,
  }) : key = keyOrMessage,
       super(
         message: message ?? keyOrMessage ?? 'Key not found in cache',
         type: 'CACHE_KEY_NOT_FOUND',
         errorCategory: ErrorCategory.programming,
       );
}

class CacheParseFailure extends CacheFailure {
  const CacheParseFailure({
    super.message = 'Failed to parse cached data',
    super.type = 'CACHE_PARSE',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class CacheExpiredFailure extends CacheFailure {
  const CacheExpiredFailure({
    super.message = 'Cached data has expired',
    super.type = 'CACHE_EXPIRED',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class CacheEvictionFailure extends CacheFailure {
  const CacheEvictionFailure({
    super.message = 'Cache was evicted due to memory pressure',
    super.type = 'CACHE_EVICTION',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class CacheInitFailure extends CacheFailure {
  const CacheInitFailure({
    super.message = 'Failed to initialize cache',
    super.type = 'CACHE_INIT',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class CacheCorruptedFailure extends CacheFailure {
  const CacheCorruptedFailure({
    super.message = 'Cache data is corrupted',
    super.type = 'CACHE_CORRUPTED',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class CacheFullFailure extends CacheFailure {
  const CacheFullFailure({
    super.message = 'Cache storage is full',
    super.type = 'CACHE_FULL',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

/// Legacy alias for [CacheKeyNotFoundFailure].
/// Prefer using [CacheKeyNotFoundFailure] directly in new code.
class KeyNotFoundFailure extends CacheKeyNotFoundFailure {
  const KeyNotFoundFailure({
    super.keyOrMessage,
    super.message,
    super.raw,
    super.stackTrace,
  });
}
