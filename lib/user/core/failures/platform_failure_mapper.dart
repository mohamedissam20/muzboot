import 'package:flutter/services.dart';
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

// ──── Media Failures ────────────────────────────────────────────────────────────
class MediaFailure extends AppError {
  const MediaFailure({
    required super.message,
    required super.type,
    super.code,
    super.raw,
    super.stackTrace,
    required super.errorCategory,
  });
}

class MediaCancelledFailure extends MediaFailure {
  const MediaCancelledFailure({
    super.message = 'No media selected',
    super.type = 'MEDIA_CANCELLED',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class LocationFailure extends AppError {
  const LocationFailure({
    required super.message,
    required super.type,
    super.code,
    super.raw,
    super.stackTrace,
    required super.errorCategory,
  });
}

class MediaDecodeFailure extends MediaFailure {
  const MediaDecodeFailure({
    super.message = 'Failed to decode media file',
    super.type = 'MEDIA_DECODE',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class MediaTooLargeFailure extends MediaFailure {
  final int? maxSizeBytes;

  const MediaTooLargeFailure({
    this.maxSizeBytes,
    super.message = 'Selected media file is too large',
    super.type = 'MEDIA_TOO_LARGE',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });

  @override
  List<Object?> get props => <Object?>[...super.props, maxSizeBytes];
}

class UnsupportedMediaFormatFailure extends MediaFailure {
  final String? format;

  const UnsupportedMediaFormatFailure({
    this.format,
    super.message = 'Unsupported media format',
    super.type = 'MEDIA_UNSUPPORTED_FORMAT',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });

  @override
  List<Object?> get props => <Object?>[...super.props, format];
}

class MediaUploadFailure extends MediaFailure {
  const MediaUploadFailure({
    super.message = 'Media upload failed',
    super.type = 'MEDIA_UPLOAD',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class MediaCropFailure extends MediaFailure {
  const MediaCropFailure({
    super.message = 'Image crop failed',
    super.type = 'MEDIA_CROP',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class VideoProcessingFailure extends MediaFailure {
  const VideoProcessingFailure({
    super.message = 'Video processing failed',
    super.type = 'VIDEO_PROCESSING',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class AudioFailure extends MediaFailure {
  const AudioFailure({
    super.message = 'Audio operation failed',
    super.type = 'AUDIO_FAILURE',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class CancelImageFailure extends MediaCancelledFailure {
  const CancelImageFailure({
    super.message = 'No media selected',
    super.raw,
    super.stackTrace,
  });
}

class LocationServiceDisabledFailure extends LocationFailure {
  const LocationServiceDisabledFailure({
    super.message = 'Location service is disabled - please turn on GPS',
    super.type = 'LOCATION_SERVICE_DISABLED',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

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

