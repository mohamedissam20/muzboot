import 'package:shopping/user/core/error/app_error.dart';

class PlatformFailure extends AppError {
  const PlatformFailure({
    required super.message,
    required super.type,
    super.code,
    required super.raw,
    required super.stackTrace,
    required super.errorCategory,
  });
}

class MissingPluginFailure extends PlatformFailure {
  const MissingPluginFailure({
    super.message = 'Required plugin is not registered for this platform',
    super.type = 'MISSING_PLUGIN',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class NativeChannelFailure extends PlatformFailure {
  const NativeChannelFailure({
    super.message = 'Native channel returned an error',
    super.type = 'NATIVE_CHANNEL_ERROR',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class HardwareUnavailableFailure extends PlatformFailure {
  const HardwareUnavailableFailure({
    super.message = 'Required hardware is not available on this device',
    super.type = 'HARDWARE_UNAVAILABLE',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class OSRestrictionFailure extends PlatformFailure {
  const OSRestrictionFailure({
    super.message = 'Operation blocked by OS or device policy',
    super.type = 'OS_RESTRICTION',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class IncompatibleOSVersionFailure extends PlatformFailure {
  const IncompatibleOSVersionFailure({
    super.message = 'App version is incompatible with OS version',
    super.type = 'INCOMPATIBLE_OS_VERSION',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Platform Failure Mapper
// ─────────────────────────────────────────────────────────────────────────────
