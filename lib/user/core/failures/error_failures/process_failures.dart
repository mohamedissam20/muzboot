import '../failure.dart';

abstract class ProcessFailure extends Failure {
  const ProcessFailure({
    required super.message,
    required super.rawError,
    required super.stackTrace,
  });
}

class ProcessStartFailure extends ProcessFailure {
  const ProcessStartFailure({
    super.message = 'The operating system could not start the process',
    required super.rawError,
    required super.stackTrace,
  });
}

class ProcessSignalFailure extends ProcessFailure {
  const ProcessSignalFailure({
    super.message = 'The process signal operation failed',
    required super.rawError,
    required super.stackTrace,
  });
}
