import 'package:flutter/services.dart';

import '../failure.dart';
import 'media_failures.dart';

class MediaFailureMapper {
  const MediaFailureMapper._();

  static Failure fromPickerCancellation({Object? rawError, StackTrace? st}) {
    return MediaCancelledFailure(rawError: rawError, stackTrace: st);
  }

  static Failure? fromPlatformException(PlatformException e, [StackTrace? st]) {
    final message = '${e.code} ${e.message ?? ''}'.toLowerCase();

    if (_containsAny(message, const ['crop', 'picker cancelled'])) {
      return MediaCropFailure(rawError: e, stackTrace: st);
    }
    if (_containsAny(message, const ['decode', 'codec'])) {
      return MediaDecodeFailure(rawError: e, stackTrace: st);
    }
    if (_containsAny(message, const ['upload', 'storage'])) {
      return MediaUploadFailure(rawError: e, stackTrace: st);
    }
    return null;
  }

  static bool _containsAny(String source, List<String> needles) =>
      needles.any(source.contains);
}
