import 'failure_abstract_class.dart';

class FirebaseFailure extends Failure {
  final String firebaseCode;

  const FirebaseFailure(
      super.message, {
        required this.firebaseCode,
      });
}


class FirebaseException implements Exception{
  final String firebaseCode;
  final String message;
  const FirebaseException(this.message,this.firebaseCode,);
}
