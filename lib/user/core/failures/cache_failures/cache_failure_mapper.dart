import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';

import 'cache_exceptions.dart';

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
