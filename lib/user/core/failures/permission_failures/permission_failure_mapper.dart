import 'package:shopping/user/core/services/local/permission_handler.dart';
import '../failure.dart';
import 'permission_failures.dart';
import 'permission_exceptions.dart';

class PermissionFailureMapper {
  const PermissionFailureMapper._();

  /// Maps any [PermissionBaseException] to the appropriate [PermissionFailure].
  static Failure fromPermissionException(
    PermissionBaseException e,
    AppPermissionType permissionType,
    StackTrace? st,
  ) {
    if (e is CameraPermissionException) {
      return CameraPermissionFailure(rawError: e, stackTrace: st);
    }
    if (e is GalleryPermissionException) {
      return GalleryPermissionFailure(rawError: e, stackTrace: st);
    }
    if (e is LocationPermissionException) {
      return LocationPermissionFailure(rawError: e, stackTrace: st);
    }
    return UnknownFailure();
  }

  static Failure fromPermissionPermanentlyDeniedException(
      PermissionPermanentlyDeniedBaseException e,
      AppPermissionType permissionType,
      StackTrace? st,
      ) {
    if (e is CameraPermissionPermanentlyDeniedException) {
      return CameraPermissionPermanentlyDeniedFailure(rawError: e, stackTrace: st);
    }
    if (e is GalleryPermissionPermanentlyDeniedException) {
      return GalleryPermissionPermanentlyDeniedFailure(rawError: e, stackTrace: st);
    }
    if (e is LocationPermissionPermanentlyDeniedException) {
      return LocationPermissionPermanentlyDeniedFailure(rawError: e, stackTrace: st);
    }
    return UnknownFailure();
  }
}
