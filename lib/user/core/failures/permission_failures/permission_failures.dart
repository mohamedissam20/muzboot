import 'package:shopping/user/core/services/local/permission_handler.dart';

import '../failure.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Permission Failures
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all permission-related failures.
class PermissionFailure extends Failure {
  const PermissionFailure({required super.message, required super.rawError, required super.stackTrace});
}

/// The permission was denied but can still be requested again.
class PermissionDeniedFailure extends PermissionFailure {
  const PermissionDeniedFailure({required AppPermissionType permission, required super.rawError, required super.stackTrace}) : super(message: '$permission permission denied');
}

/// The user selected "Never ask again" — must redirect to app settings.
class PermissionPermanentlyDeniedFailure extends PermissionFailure {
  const PermissionPermanentlyDeniedFailure({required AppPermissionType permission, required super.rawError, required super.stackTrace}) : super(message: '$permission permission permanently denied');
}

// ── Camera ───────────────────────────────────────────────────────────────────

class CameraPermissionFailure extends PermissionDeniedFailure {
  const CameraPermissionFailure({required super.rawError, required super.stackTrace}) : super(permission: AppPermissionType.camera);
}

class CameraPermissionPermanentlyDeniedFailure extends PermissionPermanentlyDeniedFailure {
  const CameraPermissionPermanentlyDeniedFailure({required super.rawError,
    required super.stackTrace,}) : super(permission: AppPermissionType.camera);
}

// ── Gallery / Photos ─────────────────────────────────────────────────────────

class GalleryPermissionFailure extends PermissionDeniedFailure {
  const GalleryPermissionFailure({required super.rawError,
    required super.stackTrace,}) : super(permission: AppPermissionType.gallery);
}

class GalleryPermissionPermanentlyDeniedFailure extends PermissionPermanentlyDeniedFailure {
  const GalleryPermissionPermanentlyDeniedFailure({required super.rawError,
    required super.stackTrace,}) : super(permission: AppPermissionType.gallery);
}

// ── Location ─────────────────────────────────────────────────────────────────

class LocationPermissionFailure extends PermissionDeniedFailure {
  const LocationPermissionFailure({required super.rawError,
    required super.stackTrace,}) : super(permission: AppPermissionType.location);
}

class LocationPermissionPermanentlyDeniedFailure extends PermissionPermanentlyDeniedFailure {
  const LocationPermissionPermanentlyDeniedFailure({required super.rawError,
    required super.stackTrace,}) : super(permission: AppPermissionType.location);
}