import 'package:shopping/user/core/error/app_error.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Argument / Input Failures
// ─────────────────────────────────────────────────────────────────────────────

/// A function or method was called with an invalid argument value.
class ArgumentErrorFailure extends AppError {
  const ArgumentErrorFailure({
    super.message = 'Invalid argument provided',
    super.type = 'ARGUMENT_ERROR',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

/// An operation exceeded the maximum call stack size, typically due to infinite recursion.
class StackOverflowFailure extends AppError {
  const StackOverflowFailure({
    super.message = 'Stack overflow occurred',
    super.type = 'STACK_OVERFLOW',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

/// An unsupported operation was attempted, such as calling a method that is not implemented.
class UnsupportedOperationFailure extends AppError {
  const UnsupportedOperationFailure({
    super.message = 'Unsupported operation attempted',
    super.type = 'UNSUPPORTED_OPERATION',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

/// A required argument was null when it was not allowed to be.
/// [errorCategory] is required because nullability context varies by call-site.
class NullArgumentFailure extends AppError {
  const NullArgumentFailure({
    super.message = 'A required argument was null',
    super.type = 'NULL_ARGUMENT',
    required super.raw,
    required super.stackTrace,
    required super.errorCategory,
  });
}

/// An index was out of bounds for a list or iterable.
class IndexOutOfBoundsFailure extends AppError {
  const IndexOutOfBoundsFailure({
    super.message = 'Index out of bounds',
    super.type = 'INDEX_OUT_OF_BOUNDS',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

/// A type cast failed at runtime.
class TypeCastFailure extends AppError {
  const TypeCastFailure({
    super.message = 'Type cast failed at runtime',
    super.type = 'TYPE_CAST_FAILURE',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

/// A state is invalid for the requested operation.
class InvalidStateFailure extends AppError {
  const InvalidStateFailure({
    super.message = 'Invalid state for the requested operation',
    super.type = 'INVALID_STATE',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

/// A concurrent modification was detected during iteration.
class ConcurrentModificationFailure extends AppError {
  const ConcurrentModificationFailure({
    super.message = 'Concurrent modification detected',
    super.type = 'CONCURRENT_MODIFICATION',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

/// The application ran out of memory.
class OutOfMemoryFailure extends AppError {
  const OutOfMemoryFailure({
    super.message =
        'Not enough memory — please close other apps and try again.',
    super.type = 'OUT_OF_MEMORY',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Error Failure Mapper
// ─────────────────────────────────────────────────────────────────────────────

class ErrorFailureMapper {
  const ErrorFailureMapper._();

  /// Maps any Dart [Error] subtype to the appropriate [AppError] failure.
  static AppError fromDartError(Error error, StackTrace? st) {
    if (error is OutOfMemoryError) {
      return OutOfMemoryFailure(raw: error, stackTrace: st);
    }
    if (error is StackOverflowError) {
      return StackOverflowFailure(raw: error, stackTrace: st);
    }
    if (error is ArgumentError) {
      return ArgumentErrorFailure(raw: error, stackTrace: st);
    }
    if (error is RangeError) {
      return IndexOutOfBoundsFailure(raw: error, stackTrace: st);
    }
    if (error is StateError) {
      return InvalidStateFailure(raw: error, stackTrace: st);
    }
    if (error is TypeError) {
      return TypeCastFailure(raw: error, stackTrace: st);
    }
    if (error is UnsupportedError) {
      return UnsupportedOperationFailure(raw: error, stackTrace: st);
    }
    if (error is ConcurrentModificationError) {
      return ConcurrentModificationFailure(raw: error, stackTrace: st);
    }
    return AppError(
      message: error.toString(),
      type: error.runtimeType.toString().toUpperCase(),
      raw: error,
      stackTrace: st,
      errorCategory: ErrorCategory.system,
    );
  }
}
