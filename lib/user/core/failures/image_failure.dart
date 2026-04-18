import 'failure_abstract_class.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Media Failures
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all media-related failures.
class MediaFailure extends Failure {
  const MediaFailure(
    super.message, {
    super.code,
    super.originalException,
    super.stackTrace,
  });
}

/// The user dismissed / cancelled the media picker without selecting anything.
class MediaCancelledFailure extends MediaFailure {
  const MediaCancelledFailure([super.message = 'No media selected'])
    : super(code: 'MEDIA_CANCELLED');
}

/// The media file could not be decoded (corrupt file or unsupported codec).
class MediaDecodeFailure extends MediaFailure {
  const MediaDecodeFailure([super.message = 'Failed to decode media file'])
    : super(code: 'MEDIA_DECODE');
}

/// The selected media exceeds the allowed size limit.
class MediaTooLargeFailure extends MediaFailure {
  final int? maxSizeBytes;
  const MediaTooLargeFailure(
    this.maxSizeBytes, [
    String message = 'Selected media file is too large',
  ]) : super(message, code: 'MEDIA_TOO_LARGE');

  @override
  List<Object?> get props => [...super.props, maxSizeBytes];
}

/// The media file format is not supported by the application.
class UnsupportedMediaFormatFailure extends MediaFailure {
  final String? format;
  const UnsupportedMediaFormatFailure(
    this.format, [
    String message = 'Unsupported media format',
  ]) : super(message, code: 'MEDIA_UNSUPPORTED_FORMAT');

  @override
  List<Object?> get props => [...super.props, format];
}

/// The media upload to a server or cloud storage failed.
class MediaUploadFailure extends MediaFailure {
  const MediaUploadFailure([super.message = 'Media upload failed'])
    : super(code: 'MEDIA_UPLOAD');
}

/// The image cropping step failed or was cancelled.
class MediaCropFailure extends MediaFailure {
  const MediaCropFailure([super.message = 'Image crop failed'])
    : super(code: 'MEDIA_CROP');
}

/// The video could not be processed (encode/transcode/thumbnail).
class VideoProcessingFailure extends MediaFailure {
  const VideoProcessingFailure([super.message = 'Video processing failed'])
    : super(code: 'VIDEO_PROCESSING');
}

/// Audio recording or playback failed.
class AudioFailure extends MediaFailure {
  const AudioFailure([super.message = 'Audio operation failed'])
    : super(code: 'AUDIO_FAILURE');
}

// ─────────────────────────────────────────────────────────────────────────────
// Backward-compatible alias
// ─────────────────────────────────────────────────────────────────────────────

/// @deprecated — use [MediaCancelledFailure] instead.
class CancelImageFailure extends MediaCancelledFailure {
  const CancelImageFailure([super.message]);
}
