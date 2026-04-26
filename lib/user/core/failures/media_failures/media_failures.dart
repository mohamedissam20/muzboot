import 'package:shopping/user/core/error/app_error.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Media Failures
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all media-related failures (image, video, audio, file picker).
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

/// The user cancelled the media picker without selecting a file.
class MediaCancelledFailure extends MediaFailure {
  const MediaCancelledFailure({
    super.message = 'No media selected',
    super.type = 'MEDIA_CANCELLED',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

/// The selected media file could not be decoded (corrupt or unsupported codec).
class MediaDecodeFailure extends MediaFailure {
  const MediaDecodeFailure({
    super.message = 'Failed to decode media file',
    super.type = 'MEDIA_DECODE',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

/// The selected media file exceeds the maximum allowed size.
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

/// The media file format is not supported by this operation.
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

/// Uploading the media file to a remote service failed.
class MediaUploadFailure extends MediaFailure {
  const MediaUploadFailure({
    super.message = 'Media upload failed',
    super.type = 'MEDIA_UPLOAD',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

/// The image crop operation failed or was cancelled.
class MediaCropFailure extends MediaFailure {
  const MediaCropFailure({
    super.message = 'Image crop failed',
    super.type = 'MEDIA_CROP',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

/// A video encoding, decoding, or processing operation failed.
class VideoProcessingFailure extends MediaFailure {
  const VideoProcessingFailure({
    super.message = 'Video processing failed',
    super.type = 'VIDEO_PROCESSING',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

/// An audio playback or recording operation failed.
class AudioFailure extends MediaFailure {
  const AudioFailure({
    super.message = 'Audio operation failed',
    super.type = 'AUDIO_FAILURE',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

/// Legacy alias for [MediaCancelledFailure].
/// Prefer using [MediaCancelledFailure] directly in new code.
class CancelImageFailure extends MediaCancelledFailure {
  const CancelImageFailure({
    super.message = 'No media selected',
    super.raw,
    super.stackTrace,
  });
}
