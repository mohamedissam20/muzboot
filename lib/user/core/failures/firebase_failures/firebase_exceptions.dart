
class AppFirebaseException implements Exception {
  final String? firebaseCode;
  final String message;

  const AppFirebaseException(this.message, [this.firebaseCode]);

  @override
  String toString() =>
      'AppFirebaseException(message: "$message"${firebaseCode != null ? ', code: "$firebaseCode"' : ''})';
}
