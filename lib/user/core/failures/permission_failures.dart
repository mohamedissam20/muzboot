import 'failure_abstract_class.dart';
import 'location_failures.dart' show LocationServiceDisabledFailure;

// ─────────────────────────────────────────────────────────────────────────────
// Permission Failures
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all permission-related failures.
class PermissionFailure extends Failure {
  const PermissionFailure(super.message, {super.code, super.originalException, super.stackTrace});
}

/// The permission was denied but can still be requested again.
class PermissionDeniedFailure extends PermissionFailure {
  const PermissionDeniedFailure(String permission)
      : super('$permission permission denied',
            code: '${permission}_PERMISSION_DENIED');
}

/// The user selected "Never ask again" — must redirect to app settings.
class PermissionPermanentlyDeniedFailure extends PermissionFailure {
  const PermissionPermanentlyDeniedFailure(String permission)
      : super(
            '$permission permission permanently denied — open app settings',
            code: '${permission}_PERMISSION_PERMANENTLY_DENIED');
}

// ── Camera ───────────────────────────────────────────────────────────────────

class CameraPermissionFailure extends PermissionDeniedFailure {
  const CameraPermissionFailure() : super('Camera');
}

class CameraPermissionPermanentlyDeniedFailure
    extends PermissionPermanentlyDeniedFailure {
  const CameraPermissionPermanentlyDeniedFailure() : super('Camera');
}

// ── Gallery / Photos ─────────────────────────────────────────────────────────

class GalleryPermissionFailure extends PermissionDeniedFailure {
  const GalleryPermissionFailure() : super('Gallery');
}

class GalleryPermissionPermanentlyDeniedFailure
    extends PermissionPermanentlyDeniedFailure {
  const GalleryPermissionPermanentlyDeniedFailure() : super('Gallery');
}

// ── Location ─────────────────────────────────────────────────────────────────

class LocationPermissionFailure extends PermissionDeniedFailure {
  const LocationPermissionFailure() : super('Location');
}

class LocationPermissionPermanentlyDeniedFailure
    extends PermissionPermanentlyDeniedFailure {
  const LocationPermissionPermanentlyDeniedFailure() : super('Location');
}


// ── Microphone ───────────────────────────────────────────────────────────────

class MicrophonePermissionFailure extends PermissionDeniedFailure {
  const MicrophonePermissionFailure() : super('Microphone');
}

class MicrophonePermissionPermanentlyDeniedFailure
    extends PermissionPermanentlyDeniedFailure {
  const MicrophonePermissionPermanentlyDeniedFailure() : super('Microphone');
}

// ── Contacts ─────────────────────────────────────────────────────────────────

class ContactsPermissionFailure extends PermissionDeniedFailure {
  const ContactsPermissionFailure() : super('Contacts');
}

class ContactsPermissionPermanentlyDeniedFailure
    extends PermissionPermanentlyDeniedFailure {
  const ContactsPermissionPermanentlyDeniedFailure() : super('Contacts');
}

// ── Notifications ─────────────────────────────────────────────────────────────

class NotificationPermissionFailure extends PermissionDeniedFailure {
  const NotificationPermissionFailure() : super('Notification');
}

class NotificationPermissionPermanentlyDeniedFailure
    extends PermissionPermanentlyDeniedFailure {
  const NotificationPermissionPermanentlyDeniedFailure()
      : super('Notification');
}

// ── Bluetooth ─────────────────────────────────────────────────────────────────

class BluetoothPermissionFailure extends PermissionDeniedFailure {
  const BluetoothPermissionFailure() : super('Bluetooth');
}

class BluetoothPermissionPermanentlyDeniedFailure
    extends PermissionPermanentlyDeniedFailure {
  const BluetoothPermissionPermanentlyDeniedFailure() : super('Bluetooth');
}

// ── Storage ──────────────────────────────────────────────────────────────────

class StoragePermissionFailure extends PermissionDeniedFailure {
  const StoragePermissionFailure() : super('Storage');
}

class StoragePermissionPermanentlyDeniedFailure
    extends PermissionPermanentlyDeniedFailure {
  const StoragePermissionPermanentlyDeniedFailure() : super('Storage');
}

// ── Phone ────────────────────────────────────────────────────────────────────

class PhonePermissionFailure extends PermissionDeniedFailure {
  const PhonePermissionFailure() : super('Phone');
}

class PhonePermissionPermanentlyDeniedFailure
    extends PermissionPermanentlyDeniedFailure {
  const PhonePermissionPermanentlyDeniedFailure() : super('Phone');
}

// ── Biometric ─────────────────────────────────────────────────────────────────

class BiometricPermissionFailure extends PermissionDeniedFailure {
  const BiometricPermissionFailure() : super('Biometric');
}

// ─────────────────────────────────────────────────────────────────────────────
// Custom Permission Exceptions (for throwing in data layer)
// ─────────────────────────────────────────────────────────────────────────────

class CameraPermissionException implements Exception {
  final String message;
  const CameraPermissionException([this.message = 'Camera permission denied']);
  @override
  String toString() => 'CameraPermissionException: $message';
}

class GalleryPermissionException implements Exception {
  final String message;
  const GalleryPermissionException(
      [this.message = 'Gallery permission denied']);
  @override
  String toString() => 'GalleryPermissionException: $message';
}

class LocationPermissionException implements Exception {
  final String message;
  const LocationPermissionException(
      [this.message = 'Location permission denied']);
  @override
  String toString() => 'LocationPermissionException: $message';
}

class MicrophonePermissionException implements Exception {
  final String message;
  const MicrophonePermissionException(
      [this.message = 'Microphone permission denied']);
  @override
  String toString() => 'MicrophonePermissionException: $message';
}

class NotificationPermissionException implements Exception {
  final String message;
  const NotificationPermissionException(
      [this.message = 'Notification permission denied']);
  @override
  String toString() => 'NotificationPermissionException: $message';
}

class BluetoothPermissionException implements Exception {
  final String message;
  const BluetoothPermissionException(
      [this.message = 'Bluetooth permission denied']);
  @override
  String toString() => 'BluetoothPermissionException: $message';
}

/// @deprecated — use [LocationServiceDisabledFailure] instead.
/// Kept for backward compatibility.
class LocationDisabledFailure extends LocationServiceDisabledFailure {
  const LocationDisabledFailure();
}