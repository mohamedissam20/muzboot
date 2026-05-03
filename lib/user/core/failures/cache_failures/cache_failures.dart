import 'package:shopping/user/core/failures/failure.dart';

abstract class CacheFailure extends Failure {
  const CacheFailure({required super.message, required super.rawError, required super.stackTrace});
}

class CacheKeyNotFoundFailure extends CacheFailure {
  final String key;

  const CacheKeyNotFoundFailure({required this.key, required super.rawError, required super.stackTrace}) : super(message: '$key not found in cache');
}
