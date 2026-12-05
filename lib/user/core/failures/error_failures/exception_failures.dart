import '../failure.dart';

abstract class ExceptionFailure extends Failure {
  const ExceptionFailure({
    required super.message,
    required super.rawError,
    required super.stackTrace,
  });
}

class UnhandledExceptionFailure extends ExceptionFailure {
  const UnhandledExceptionFailure({
    super.message = 'An unclassified exception occurred',
    required super.rawError,
    required super.stackTrace,
  });
}

class ThrownObjectFailure extends Failure {
  const ThrownObjectFailure({
    super.message = 'A non-exception object was thrown',
    required super.rawError,
    required super.stackTrace,
  });
}

class IoFailure extends ExceptionFailure {
  const IoFailure({
    super.message = 'An input/output operation failed',
    required super.rawError,
    required super.stackTrace,
  });
}
