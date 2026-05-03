class KeyNotFoundException implements Exception {
  final String key;

  const KeyNotFoundException(this.key);

  @override
  String toString() => 'KeyNotFoundException: $key';
}
