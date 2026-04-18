import 'failure_abstract_class.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Argument / Input Failures
// ─────────────────────────────────────────────────────────────────────────────

/// A function or method was called with an invalid argument value.
class ArgumentErrorFailure extends Failure {
  const ArgumentErrorFailure(super.message) : super(code: 'INVALID_ARGUMENT');
}

/// A required argument was null when it was not allowed to be.
class NullArgumentFailure extends Failure {
  const NullArgumentFailure([super.message = 'A required argument was null'])
    : super(code: 'NULL_ARGUMENT');
}

/// An index was out of bounds for a list or iterable.
class IndexOutOfBoundsFailure extends Failure {
  const IndexOutOfBoundsFailure([super.message = 'Index out of bounds'])
    : super(code: 'INDEX_OUT_OF_BOUNDS');
}

/// A type cast failed at runtime.
class TypeCastFailure extends Failure {
  const TypeCastFailure([super.message = 'Type cast failed'])
    : super(code: 'TYPE_CAST');
}

/// A state is invalid for the requested operation.
class InvalidStateFailure extends Failure {
  const InvalidStateFailure([
    super.message = 'Invalid state for this operation',
  ]) : super(code: 'INVALID_STATE');
}
