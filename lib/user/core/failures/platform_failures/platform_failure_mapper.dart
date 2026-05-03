import 'package:flutter/services.dart';

import '../failure.dart';
import '../location_failures/location_failures.dart';
import '../media_failures/media_failures.dart';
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
    if (_containsAny(msg, const <String>['crop', 'picker cancelled'])) {
      return MediaCropFailure(rawError: e, stackTrace: st);
    }
    if (_containsAny(msg, const <String>['decode', 'codec'])) {
      return MediaDecodeFailure(rawError: e, stackTrace: st);
    }
    if (_containsAny(msg, const <String>['upload', 'storage'])) {
      return MediaUploadFailure(rawError: e, stackTrace: st);
    }
    return NativeChannelFailure(rawError: e, stackTrace: st);
  }

  static Failure fromMissingPluginException(
      MissingPluginException e,
      StackTrace? st,
      ) {
    return MissingPluginFailure(rawError: e, stackTrace: st);
  }

  static bool _containsAny(String? source, List<String> needles) {
    if (source == null) return false;
    for (final needle in needles) {
      if (source.contains(needle)) return true;
    }
    return false;
  }
}
