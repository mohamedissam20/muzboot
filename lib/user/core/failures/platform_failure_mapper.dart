import 'package:flutter/services.dart';
import 'package:shopping/user/core/error/app_error.dart';

import 'image_failure.dart';
import 'location_failures.dart';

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

class PlatformFailureMapper {
  const PlatformFailureMapper._();

  /// Maps PlatformException to appropriate platform failure
  static AppError fromPlatformException(PlatformException e, StackTrace? st) {
    final msg = e.message?.toLowerCase() ?? '';
    final code = e.code.toLowerCase();

    if (code.contains('location') && code.contains('disabled')) {
      return LocationServiceDisabledFailure(raw: e, stackTrace: st);
    }
    if (msg.contains('location service') && msg.contains('disabled')) {
      return LocationServiceDisabledFailure(raw: e, stackTrace: st);
    }
    if (msg.contains('hardware')) {
      return HardwareUnavailableFailure(raw: e, stackTrace: st);
    }
    if (msg.contains('os')) {
      return OSRestrictionFailure(raw: e, stackTrace: st);
    }
    if (msg.contains('version')) {
      return IncompatibleOSVersionFailure(raw: e, stackTrace: st);
    }
    if (_containsAny(msg, const <String>['crop', 'picker cancelled'])) {
      return MediaCropFailure(raw: e, stackTrace: st);
    }
    if (_containsAny(msg, const <String>['decode', 'codec'])) {
      return MediaDecodeFailure(raw: e, stackTrace: st);
    }
    if (_containsAny(msg, const <String>['upload', 'storage'])) {
      return MediaUploadFailure(raw: e, stackTrace: st);
    }
    return NativeChannelFailure(raw: e, stackTrace: st);
  }

  /// Maps MissingPluginException to plugin failure
  static AppError fromMissingPluginException(
    MissingPluginException e,
    StackTrace? st,
  ) {
    return MissingPluginFailure(raw: e, stackTrace: st);
  }

  /// Helper to check if any needle is contained in source
  static bool _containsAny(String? source, List<String> needles) {
    if (source == null) return false;
    for (final needle in needles) {
      if (source.contains(needle)) return true;
    }
    return false;
  }
}

