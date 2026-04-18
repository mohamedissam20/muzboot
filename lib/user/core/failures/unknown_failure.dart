import 'failure_abstract_class.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Unknown / Unexpected Failures
// ─────────────────────────────────────────────────────────────────────────────

/// Catch-all failure for any exception that could not be mapped to a known type.
/// Always preserve the [originalException] and [stackTrace] for debugging.
class UnknownFailure extends Failure {
  const UnknownFailure(
    super.message, {
    super.originalException,
    super.stackTrace,
  }) : super(code: 'UNKNOWN');

  @override
  String get displayMessage =>
      'An unexpected error occurred. Please try again.';
}
