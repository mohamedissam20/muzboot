import 'package:shopping/user/core/error/app_error.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Out of Memory Failure
// ─────────────────────────────────────────────────────────────────────────────

/// The device ran out of available memory to complete the operation.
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
