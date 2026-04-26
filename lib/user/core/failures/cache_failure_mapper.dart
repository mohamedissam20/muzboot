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
    String? keyOrMessage,
    String? message,
    Object? raw,
    StackTrace? stackTrace,
  }) : super(
         keyOrMessage: keyOrMessage,
         message: message,
         raw: raw,
         stackTrace: stackTrace,
       );
}

class CacheFailureMapper {
  const CacheFailureMapper._();

  /// Maps CacheException to appropriate cache failure
  static AppError fromCacheException(CacheException e, StackTrace? st) {
    final normalized = e.code.trim().toUpperCase();

    switch (normalized) {
      case 'CACHE_READ':
        return CacheReadFailure(raw: e, stackTrace: st);
      case 'CACHE_WRITE':
        return CacheWriteFailure(raw: e, stackTrace: st);
      case 'CACHE_KEY_NOT_FOUND':
      case 'KEY_NOT_FOUND':
        return CacheKeyNotFoundFailure(raw: e, stackTrace: st);
      case 'CACHE_PARSE':
        return CacheParseFailure(raw: e, stackTrace: st);
      case 'CACHE_EXPIRED':
        return CacheExpiredFailure(raw: e, stackTrace: st);
      case 'CACHE_EVICTION':
        return CacheEvictionFailure(raw: e, stackTrace: st);
      case 'CACHE_INIT':
        return CacheInitFailure(raw: e, stackTrace: st);
      case 'CACHE_CORRUPTED':
        return CacheCorruptedFailure(raw: e, stackTrace: st);
      case 'CACHE_FULL':
        return CacheFullFailure(raw: e, stackTrace: st);
      default:
        return CacheReadFailure(message: e.message, raw: e, stackTrace: st);
    }
  }

  /// Maps KeyNotFoundException to cache key not found failure
  static AppError fromKeyNotFoundException(
    KeyNotFoundException e,
    StackTrace? st,
  ) {
    return CacheKeyNotFoundFailure(raw: e, stackTrace: st);
  }
}

class KeyNotFoundException implements Exception {
  final String message;

  const KeyNotFoundException([this.message = 'Key not found']);

  @override
  String toString() => 'KeyNotFoundException: $message';
}

class CacheException implements Exception {
  final String message;
  final String code;

  const CacheException(this.message, this.code);

  @override
  String toString() => 'CacheException: $message (Code: $code)';
}
