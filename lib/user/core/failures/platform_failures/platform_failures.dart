import '../failure.dart';

class PlatformFailure extends Failure {
  const PlatformFailure({
    required super.message,
    required super.rawError,
    required super.stackTrace,
  });
}

class MissingPluginFailure extends PlatformFailure {
  const MissingPluginFailure({
    super.message = 'Required plugin is not registered for this platform',
    required super.rawError,
    required super.stackTrace,
  });
}

class NativeChannelFailure extends PlatformFailure {
  const NativeChannelFailure({
    super.message = 'Native channel returned an error',
    required super.rawError,
    required super.stackTrace,
  });
}

class HardwareUnavailableFailure extends PlatformFailure {
  const HardwareUnavailableFailure({
    super.message = 'Required hardware is not available on this device',
    required super.rawError,
    required super.stackTrace,
  });
}

class OSRestrictionFailure extends PlatformFailure {
  const OSRestrictionFailure({
    super.message = 'Operation blocked by OS or device policy',
    required super.rawError,
    required super.stackTrace,
  });
}

class IncompatibleOSVersionFailure extends PlatformFailure {
  const IncompatibleOSVersionFailure({
    super.message = 'App version is incompatible with OS version',
    required super.rawError,
    required super.stackTrace,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Platform Failure Mapper
// ─────────────────────────────────────────────────────────────────────────────
