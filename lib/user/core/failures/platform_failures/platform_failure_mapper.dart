import 'package:flutter/services.dart';

import '../failure.dart';
import '../location_failures/location_failures.dart';
import '../media_failures/media_failure_mapper.dart';
import 'platform_failures.dart';

class PlatformFailureMapper {
  const PlatformFailureMapper._();

  static Failure fromPlatformException(PlatformException e, StackTrace? st) {
    final msg = e.message?.toLowerCase() ?? '';
    final code = e.code.toLowerCase();

    if (code.contains('location') && code.contains('disabled')) {
      return LocationServiceDisabledFailure(rawError: e, stackTrace: st);
    }
    if (msg.contains('location service') && msg.contains('disabled')) {
      return LocationServiceDisabledFailure(rawError: e, stackTrace: st);
    }
    if (msg.contains('hardware')) {
      return HardwareUnavailableFailure(rawError: e, stackTrace: st);
    }
    if (msg.contains('os')) {
      return OSRestrictionFailure(rawError: e, stackTrace: st);
    }
    if (msg.contains('version')) {
      return IncompatibleOSVersionFailure(rawError: e, stackTrace: st);
    }
    final mediaFailure = MediaFailureMapper.fromPlatformException(e, st);
    if (mediaFailure != null) return mediaFailure;
    return NativeChannelFailure(rawError: e, stackTrace: st);
  }

  static Failure fromMissingPluginException(
    MissingPluginException e,
    StackTrace? st,
  ) {
    return MissingPluginFailure(rawError: e, stackTrace: st);
  }

}
