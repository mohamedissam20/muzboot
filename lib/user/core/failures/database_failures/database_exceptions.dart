
class DatabaseException implements Exception {
  final String message;
  final String code;
  const DatabaseException(this.message, this.code);

  @override
  String toString() => 'DatabaseException: $message (Code: $code)';
}
