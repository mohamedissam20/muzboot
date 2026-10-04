import 'package:shopping/user/core/failures/failure.dart';

abstract class CacheFailure extends Failure {
  const CacheFailure({
    required super.message,
    required super.rawError,
    required super.stackTrace,
  });
}

class CacheReadFailure extends CacheFailure {
  const CacheReadFailure({
    super.message = 'Unable to read cached data',
    required super.rawError,
    required super.stackTrace,
  });
}

class CacheWriteFailure extends CacheFailure {
  const CacheWriteFailure({
    super.message = 'Unable to save data to cache',
    required super.rawError,
    required super.stackTrace,
  });
}

class CacheExpiredFailure extends CacheFailure {
  const CacheExpiredFailure({
    super.message = 'Cached data has expired',
    required super.rawError,
    required super.stackTrace,
  });
}

class CacheCorruptedFailure extends CacheFailure {
  const CacheCorruptedFailure({
    super.message = 'Cached data is corrupted or unreadable',
    required super.rawError,
    required super.stackTrace,
  });
}

class CacheKeyNotFoundFailure extends CacheFailure {
  final String key;

  const CacheKeyNotFoundFailure({
    required this.key,
    required super.rawError,
    required super.stackTrace,
  }) : super(message: 'Key "$key" was not found in cache');
}
