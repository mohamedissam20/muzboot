import 'failure_abstract_class.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Out of Memory Failure
// ─────────────────────────────────────────────────────────────────────────────

/// The device ran out of available memory to complete the operation.
class OutOfMemoryFailure extends Failure {
  const OutOfMemoryFailure([super.message = 'Out of memory'])
    : super(code: 'OUT_OF_MEMORY');

  @override
  String get displayMessage =>
      'Not enough memory — please close other apps and try again.';
}
