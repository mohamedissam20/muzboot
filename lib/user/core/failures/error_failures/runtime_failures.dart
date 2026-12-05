import '../failure.dart';

abstract class RuntimeFailure extends Failure {
  const RuntimeFailure({
    required super.message,
    required super.rawError,
    required super.stackTrace,
  });
}

class ArgumentErrorFailure extends RuntimeFailure {
  const ArgumentErrorFailure({
    super.message = 'Invalid argument provided',
    required super.rawError,
    required super.stackTrace,
  });
}

class StackOverflowFailure extends RuntimeFailure {
  const StackOverflowFailure({
    super.message = 'Stack overflow occurred',
    required super.rawError,
    required super.stackTrace,
  });
}

class UnsupportedOperationFailure extends RuntimeFailure {
  const UnsupportedOperationFailure({
    super.message = 'Unsupported operation attempted',
    required super.rawError,
    required super.stackTrace,
  });
}

class NullArgumentFailure extends RuntimeFailure {
  const NullArgumentFailure({
    super.message = 'A required argument was null',
    required super.rawError,
    required super.stackTrace,
  });
}

class IndexOutOfBoundsFailure extends RuntimeFailure {
  const IndexOutOfBoundsFailure({
    super.message = 'Index out of bounds',
    required super.rawError,
    required super.stackTrace,
  });
}

class TypeCastFailure extends RuntimeFailure {
  const TypeCastFailure({
    super.message = 'Type cast failed at runtime',
    required super.rawError,
    required super.stackTrace,
  });
}

class InvalidStateFailure extends RuntimeFailure {
  const InvalidStateFailure({
    super.message = 'Invalid state for the requested operation',
    required super.rawError,
    required super.stackTrace,
  });
}

class ConcurrentModificationFailure extends RuntimeFailure {
  const ConcurrentModificationFailure({
    super.message = 'Concurrent modification detected',
    required super.rawError,
    required super.stackTrace,
  });
}

class OutOfMemoryFailure extends RuntimeFailure {
  const OutOfMemoryFailure({
    super.message = 'Not enough memory. Close other apps and try again.',
    required super.rawError,
    required super.stackTrace,
  });
}

class AssertionFailure extends RuntimeFailure {
  const AssertionFailure({
    super.message = 'A runtime assertion failed',
    required super.rawError,
    required super.stackTrace,
  });
}

class FlutterFrameworkFailure extends RuntimeFailure {
  const FlutterFrameworkFailure({
    super.message = 'A Flutter framework operation failed',
    required super.rawError,
    required super.stackTrace,
  });
}

class DartErrorFailure extends RuntimeFailure {
  const DartErrorFailure({
    super.message = 'An unclassified Dart error occurred',
    required super.rawError,
    required super.stackTrace,
  });
}

class MissingMethodFailure extends RuntimeFailure {
  const MissingMethodFailure({
    super.message = 'A requested method or member does not exist',
    required super.rawError,
    required super.stackTrace,
  });
}

class UnimplementedOperationFailure extends RuntimeFailure {
  const UnimplementedOperationFailure({
    super.message = 'This operation is not implemented',
    required super.rawError,
    required super.stackTrace,
  });
}
