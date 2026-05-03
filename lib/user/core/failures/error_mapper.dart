import 'package:shopping/user/core/failures/failure.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Argument / Input Failures
// ─────────────────────────────────────────────────────────────────────────────

/// A function or method was called with an invalid argument value.
class ArgumentErrorFailure extends Failure {
  const ArgumentErrorFailure({super.message = 'Invalid argument provided', required super.rawError, required super.stackTrace});
}

/// An operation exceeded the maximum call stack size, typically due to infinite recursion.
class StackOverflowFailure extends Failure {
  const StackOverflowFailure({super.message = 'Stack overflow occurred', required super.rawError, required super.stackTrace});
}

/// An unsupported operation was attempted, such as calling a method that is not implemented.
class UnsupportedOperationFailure extends Failure {
  const UnsupportedOperationFailure({super.message = 'Unsupported operation attempted', required super.rawError, required super.stackTrace});
}

/// A required argument was null when it was not allowed to be.
/// [errorCategory] is required because nullability context varies by call-site.
class NullArgumentFailure extends Failure {
  const NullArgumentFailure({super.message = 'A required argument was null', required super.rawError, required super.stackTrace});
}

/// An index was out of bounds for a list or iterable.
class IndexOutOfBoundsFailure extends Failure {
  const IndexOutOfBoundsFailure({super.message = 'Index out of bounds', required super.rawError, required super.stackTrace});
}

/// A type cast failed at runtime.
class TypeCastFailure extends Failure {
  const TypeCastFailure({super.message = 'Type cast failed at runtime', required super.rawError, required super.stackTrace});
}

/// A state is invalid for the requested operation.
class InvalidStateFailure extends Failure {
  const InvalidStateFailure({super.message = 'Invalid state for the requested operation', required super.rawError, required super.stackTrace});
}

/// A concurrent modification was detected during iteration.
class ConcurrentModificationFailure extends Failure {
  const ConcurrentModificationFailure({super.message = 'Concurrent modification detected', required super.rawError, required super.stackTrace});
}

/// The application ran out of memory.
class OutOfMemoryFailure extends Failure {
  const OutOfMemoryFailure({super.message = 'Not enough memory — please close other apps and try again.', required super.rawError, required super.stackTrace});
}

// ─────────────────────────────────────────────────────────────────────────────
// Error Failure Mapper
// ─────────────────────────────────────────────────────────────────────────────

class ErrorFailureMapper {
  const ErrorFailureMapper._();

  /// Maps any Dart [Error] subtype to the appropriate [Failure] failure.
  static Failure fromDartError(Error e, [StackTrace? st]) {
    if (e is OutOfMemoryError) {
      return OutOfMemoryFailure(rawError: e, stackTrace: st);
    }
    if (e is StackOverflowError) {
      return StackOverflowFailure(rawError: e, stackTrace: st);
    }
    if (e is ArgumentError) {
      return ArgumentErrorFailure(rawError: e, stackTrace: st);
    }
    if (e is RangeError) {
      return IndexOutOfBoundsFailure(rawError: e, stackTrace: st);
    }
    if (e is StateError) {
      return InvalidStateFailure(rawError: e, stackTrace: st);
    }
    if (e is TypeError) {
      return TypeCastFailure(rawError: e, stackTrace: st);
    }
    if (e is UnsupportedError) {
      return UnsupportedOperationFailure(rawError: e, stackTrace: st);
    }
    if (e is ConcurrentModificationError) {
      return ConcurrentModificationFailure(rawError: e, stackTrace: st);
    }
    return UnknownFailure(rawError: e, stackTrace: st);
  }
}
