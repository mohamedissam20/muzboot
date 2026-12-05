import '../network_transport_failures.dart';

abstract class HttpStatusFailure extends NetworkFailure {
  const HttpStatusFailure({
    required super.message,
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class UnexpectedHttpStatusFailure extends HttpStatusFailure {
  const UnexpectedHttpStatusFailure({
    required super.message,
    required super.code,
    required super.rawError,
    required super.stackTrace,
  });
}
