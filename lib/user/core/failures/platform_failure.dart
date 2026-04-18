import 'failure_abstract_class.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Platform Failures
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all platform / native-channel failures.
class PlatformFailure extends Failure {
  const PlatformFailure(
    super.message, {
    required super.code,
    super.originalException,
    super.stackTrace,
  });
}

/// A Flutter plugin is not registered for the current platform.
class MissingPluginFailure extends PlatformFailure {
  const MissingPluginFailure([
    super.message = 'Flutter plugin is not registered for this platform',
  ]) : super(code: 'MISSING_PLUGIN');
}

/// A native/platform channel returned an error.
class NativeChannelFailure extends PlatformFailure {
  const NativeChannelFailure(
    super.message, {
    String channelCode = 'CHANNEL_ERROR',
  }) : super(code: channelCode);
}

/// Required hardware (e.g. camera module, NFC chip) is not present on the device.
class HardwareUnavailableFailure extends PlatformFailure {
  const HardwareUnavailableFailure([
    super.message = 'Required hardware is not available on this device',
  ]) : super(code: 'HARDWARE_UNAVAILABLE');
}

/// The OS or device policy (e.g. MDM / enterprise restriction) blocked the operation.
class OSRestrictionFailure extends PlatformFailure {
  const OSRestrictionFailure([
    super.message = 'Operation blocked by OS or device policy',
  ]) : super(code: 'OS_RESTRICTION');
}

/// The app version is incompatible with the OS version.
class IncompatibleOSVersionFailure extends PlatformFailure {
  const IncompatibleOSVersionFailure([
    super.message = 'App is not compatible with this OS version',
  ]) : super(code: 'INCOMPATIBLE_OS_VERSION');
}
