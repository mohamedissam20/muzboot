import 'package:shopping/user/core/error/app_error.dart';
import 'permission_failures.dart';
import 'permission_exceptions.dart';

class PermissionFailureMapper {
  const PermissionFailureMapper._();

  /// Maps any [PermissionBaseException] to the appropriate [PermissionFailure].
  static AppError fromPermissionException(
    PermissionBaseException e,
    StackTrace? st,
  ) {
    if (e is CameraPermissionException) {
      return CameraPermissionFailure(raw: e, stackTrace: st);
    }
    if (e is GalleryPermissionException) {
      return GalleryPermissionFailure(raw: e, stackTrace: st);
    }
    if (e is LocationPermissionException) {
      return LocationPermissionFailure(raw: e, stackTrace: st);
    }
    if (e is MicrophonePermissionException) {
      return MicrophonePermissionFailure(raw: e, stackTrace: st);
    }
    if (e is NotificationPermissionException) {
      return NotificationPermissionFailure(raw: e, stackTrace: st);
    }
    if (e is BluetoothPermissionException) {
      return BluetoothPermissionFailure(raw: e, stackTrace: st);
    }
    return AppError(
      message: e.message,
      type: 'PERMISSION_DENIED',
      raw: e,
      stackTrace: st,
      errorCategory: ErrorCategory.system,
    );
  }
}
