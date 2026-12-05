import 'package:shopping/user/core/failures/failure.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Media Failures
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all media-related failures (image, video, audio, file picker).
class MediaFailure extends Failure {
  const MediaFailure({
    required super.message,
    required super.rawError,
    required super.stackTrace,
  });
}

/// The user cancelled the media picker without selecting a file.
class MediaCancelledFailure extends MediaFailure {
  const MediaCancelledFailure({
    super.message = 'No media selected',
    required super.rawError,
    required super.stackTrace,
  });
}

/// The selected media file could not be decoded (corrupt or unsupported codec).
class MediaDecodeFailure extends MediaFailure {
  const MediaDecodeFailure({
    super.message = 'Failed to decode media file',
    required super.rawError,
    required super.stackTrace,
  });
}

/// Uploading the media file to a remote service failed.
class MediaUploadFailure extends MediaFailure {
  const MediaUploadFailure({
    super.message = 'Media upload failed',
    required super.rawError,
    required super.stackTrace,
  });
}

/// The image crop operation failed or was cancelled.
class MediaCropFailure extends MediaFailure {
  const MediaCropFailure({
    super.message = 'Image crop failed',
    required super.rawError,
    required super.stackTrace,
  });
}
