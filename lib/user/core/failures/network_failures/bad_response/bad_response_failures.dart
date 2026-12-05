import '../network_transport_failures.dart';

abstract class BadResponseFailure extends NetworkFailure {
  const BadResponseFailure({
    required super.message,
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class InvalidArgumentFailure extends BadResponseFailure {
  const InvalidArgumentFailure({
    super.message = 'The request contains invalid or missing values',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}
