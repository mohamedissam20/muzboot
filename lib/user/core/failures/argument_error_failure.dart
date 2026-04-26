import 'package:shopping/user/core/error/app_error.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Argument / Input Failures
// ─────────────────────────────────────────────────────────────────────────────

/// A function or method was called with an invalid argument value.
class ArgumentErrorFailure extends AppError {
  const ArgumentErrorFailure({super.message = 'Invalid argument provided', super.type = 'ARGUMENT_ERROR', required super.raw, required super.stackTrace, super.errorCategory = ErrorCategory.programming});
}

/// An operation exceeded the maximum call stack size, typically due to infinite recursion.
class StackOverflowFailure extends AppError {
  const StackOverflowFailure({super.message = 'Stack overflow occurred', super.type = 'STACK_OVERFLOW', required super.raw, required super.stackTrace, super.errorCategory = ErrorCategory.system});
}

/// An unsupported operation was attempted, such as calling a method that is not implemented.
class UnsupportedOperationFailure extends AppError {
  const UnsupportedOperationFailure({super.message = 'Unsupported operation attempted', super.type = 'UNSUPPORTED_OPERATION', required super.raw, required super.stackTrace, super.errorCategory = ErrorCategory.programming});
}

/// A required argument was null when it was not allowed to be.
class NullArgumentFailure extends AppError {
  const NullArgumentFailure({super.message = 'A required argument was null', super.type = 'NULL_ARGUMENT', required super.raw, required super.stackTrace, required super.errorCategory});
}

/// An index was out of bounds for a list or iterable.
class IndexOutOfBoundsFailure extends AppError {
  const IndexOutOfBoundsFailure({super.message = 'Index out of bounds', super.type = 'INDEX_OUT_OF_BOUNDS', required super.raw, required super.stackTrace, super.errorCategory = ErrorCategory.programming});
}

/// A type cast failed at runtime.
class TypeCastFailure extends AppError {
  const TypeCastFailure({super.message = 'Type cast failed at runtime', super.type = 'TYPE_CAST_FAILURE', required super.raw, required super.stackTrace, super.errorCategory = ErrorCategory.programming});
}

/// A state is invalid for the requested operation.
class InvalidStateFailure extends AppError {
  const InvalidStateFailure({super.message = 'Invalid state for the requested operation', super.type = 'INVALID_STATE', required super.raw, required super.stackTrace, super.errorCategory = ErrorCategory.programming});
}

/// A concurrent modification was detected during iteration.
class ConcurrentModificationFailure extends AppError {
  const ConcurrentModificationFailure({super.message = 'Concurrent modification detected', super.type = 'CONCURRENT_MODIFICATION', required super.raw, required super.stackTrace, super.errorCategory = ErrorCategory.programming});
}

