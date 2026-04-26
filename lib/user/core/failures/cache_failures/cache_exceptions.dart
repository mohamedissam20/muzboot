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
