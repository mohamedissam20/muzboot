import 'package:shopping/shared/failures/failure_abstract_class.dart';

class KeyNotFoundFailure extends Failure{
  KeyNotFoundFailure(super.message);
}

class KeyNotFoundException implements Exception{
  final String message;
  const KeyNotFoundException([this.message = "Key not found"]);
}