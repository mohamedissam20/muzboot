import '../failure.dart';
import 'permission_exceptions.dart';
import 'permission_failures.dart';

class PermissionFailureMapper {
  static Failure fromPermissionException(
    PermissionBaseException error, [
    StackTrace? stackTrace,
  ]) {
    if (error is CameraPermissionException) {
      return CameraPermissionFailure(rawError: error, stackTrace: stackTrace);
    }
    if (error is GalleryPermissionException) {
      return GalleryPermissionFailure(rawError: error, stackTrace: stackTrace);
    }
    if (error is LocationPermissionException) {
      return LocationPermissionFailure(rawError: error, stackTrace: stackTrace);
    }

    return PermissionDeniedFailure(
      permission: error.permissionType,
      message: error.message,
      rawError: error,
      stackTrace: stackTrace,
    );
  }

  static Failure fromPermissionPermanentlyDeniedException(
    PermissionPermanentlyDeniedBaseException error, [
    StackTrace? stackTrace,
  ]) {
    if (error is CameraPermissionPermanentlyDeniedException) {
      return CameraPermissionPermanentlyDeniedFailure(
        rawError: error,
        stackTrace: stackTrace,
      );
    }
    if (error is GalleryPermissionPermanentlyDeniedException) {
      return GalleryPermissionPermanentlyDeniedFailure(
        rawError: error,
        stackTrace: stackTrace,
      );
    }
    if (error is LocationPermissionPermanentlyDeniedException) {
      return LocationPermissionPermanentlyDeniedFailure(
        rawError: error,
        stackTrace: stackTrace,
      );
    }

    return PermissionPermanentlyDeniedFailure(
      permission: error.permissionType,
      message: error.message,
      rawError: error,
      stackTrace: stackTrace,
    );
  }
}
