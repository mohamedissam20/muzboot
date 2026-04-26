
class PermissionBaseException implements Exception {
  final String message;
  const PermissionBaseException(this.message);
}

class CameraPermissionException extends PermissionBaseException {
  const CameraPermissionException([
    super.message = 'Camera permission denied',
  ]);
  @override
  String toString() => 'CameraPermissionException: $message';
}

class GalleryPermissionException extends PermissionBaseException {
  const GalleryPermissionException([
    super.message = 'Gallery permission denied',
  ]);
  @override
  String toString() => 'GalleryPermissionException: $message';
}

class LocationPermissionException extends PermissionBaseException {
  const LocationPermissionException([
    super.message = 'Location permission denied',
  ]);
  @override
  String toString() => 'LocationPermissionException: $message';
}

class MicrophonePermissionException extends PermissionBaseException {
  const MicrophonePermissionException([
    super.message = 'Microphone permission denied',
  ]);
  @override
  String toString() => 'MicrophonePermissionException: $message';
}

class NotificationPermissionException extends PermissionBaseException {
  const NotificationPermissionException([
    super.message = 'Notification permission denied',
  ]);
  @override
  String toString() => 'NotificationPermissionException: $message';
}

class BluetoothPermissionException extends PermissionBaseException {
  const BluetoothPermissionException([
    super.message = 'Bluetooth permission denied',
  ]);
  @override
  String toString() => 'BluetoothPermissionException: $message';
}
