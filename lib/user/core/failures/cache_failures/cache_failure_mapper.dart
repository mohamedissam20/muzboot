import '../failure.dart';
import 'cache_exceptions.dart';
import 'cache_failures.dart';

class CacheFailureMapper {
  const CacheFailureMapper._();

  static Failure fromKeyNotFoundException(
    KeyNotFoundException e, [
    StackTrace? st,
  ]) {
    return CacheKeyNotFoundFailure(key: e.key, rawError: e, stackTrace: st);
  }
}
