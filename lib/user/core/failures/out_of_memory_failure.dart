import '../error/app_error.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Out of Memory Failure
// ─────────────────────────────────────────────────────────────────────────────

/// The device ran out of available memory to complete the operation.
class OutOfMemoryFailure extends AppError {
  const OutOfMemoryFailure({
    super.message = 'Not enough memory — please close other apps and try again.',
    super.type = 'OutOfMemoryFailure',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system
  });
}
