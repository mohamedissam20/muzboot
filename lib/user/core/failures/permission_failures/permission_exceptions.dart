import '../../permissions/app_permission_type.dart';

class PermissionBaseException implements Exception {
  final AppPermissionType permissionType;
  final String message;
  const PermissionBaseException(this.permissionType, this.message);
}

class CameraPermissionException extends PermissionBaseException {
  const CameraPermissionException([
    super.permissionType = AppPermissionType.camera,
    super.message = 'Camera permission denied',
  ]);
}

class GalleryPermissionException extends PermissionBaseException {
  const GalleryPermissionException([
    super.permissionType = AppPermissionType.gallery,
    super.message = 'Gallery permission denied',
  ]);
}

class LocationPermissionException extends PermissionBaseException {
  const LocationPermissionException([
    super.permissionType = AppPermissionType.location,
    super.message = 'Location permission denied',
  ]);
}

class PermissionPermanentlyDeniedBaseException implements Exception {
  final AppPermissionType permissionType;
  final String message;
  const PermissionPermanentlyDeniedBaseException(
    this.permissionType,
    this.message,
  );
}

class CameraPermissionPermanentlyDeniedException
    extends PermissionPermanentlyDeniedBaseException {
  const CameraPermissionPermanentlyDeniedException([
    super.permissionType = AppPermissionType.camera,
    super.message = 'Camera permission denied',
  ]);
}

class GalleryPermissionPermanentlyDeniedException
    extends PermissionPermanentlyDeniedBaseException {
  const GalleryPermissionPermanentlyDeniedException([
    super.permissionType = AppPermissionType.gallery,
    super.message = 'Gallery permission denied',
  ]);
}

class LocationPermissionPermanentlyDeniedException
    extends PermissionPermanentlyDeniedBaseException {
  const LocationPermissionPermanentlyDeniedException([
    super.permissionType = AppPermissionType.location,
    super.message = 'Location permission denied',
  ]);
}
