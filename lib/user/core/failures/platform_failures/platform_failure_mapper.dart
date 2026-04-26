import 'package:flutter/services.dart';

import 'package:shopping/user/core/error/app_error.dart';
import '../location_failures/location_failures.dart';
import '../media_failures/media_failures.dart';
import 'platform_failures.dart';

class PlatformFailureMapper {
  const PlatformFailureMapper._();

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

  static AppError fromMissingPluginException(
    MissingPluginException e,
    StackTrace? st,
  ) {
    return MissingPluginFailure(raw: e, stackTrace: st);
  }

  static bool _containsAny(String? source, List<String> needles) {
    if (source == null) return false;
    for (final needle in needles) {
      if (source.contains(needle)) return true;
    }
    return false;
  }
}
