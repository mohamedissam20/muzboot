import 'package:shopping/user/core/error/app_error.dart';
import 'location_failures.dart' show LocationServiceDisabledFailure;

// ─────────────────────────────────────────────────────────────────────────────
// Permission Failures
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all permission-related failures.
class PermissionFailure extends AppError {
  const PermissionFailure({
    required super.message,
    required super.type,
    super.code,
    required super.raw,
    required super.errorCategory,
    required super.stackTrace,
});
}

/// The permission was denied but can still be requested again.
class PermissionDeniedFailure extends PermissionFailure {
  const PermissionDeniedFailure({required String permission,required super.raw,required super.stackTrace}) : super(
    message: '$permission permission denied',
    type: '${permission}_PERMISSION_DENIED',
    errorCategory: ErrorCategory.system,
  );
}

/// The user selected "Never ask again" — must redirect to app settings.
class PermissionPermanentlyDeniedFailure extends PermissionFailure {
  const PermissionPermanentlyDeniedFailure({required String permission,required super.raw,required super.stackTrace}) : super(
    message: '$permission permission permanently denied',
    type: '${permission}_PERMISSION_PERMANENTLY_DENIED',
    errorCategory: ErrorCategory.system,
  );
}

// ── Camera ───────────────────────────────────────────────────────────────────

class CameraPermissionFailure extends PermissionDeniedFailure {
  const CameraPermissionFailure({required super.raw,required super.stackTrace}) : super(permission: 'Camera');
}

class CameraPermissionPermanentlyDeniedFailure
    extends PermissionPermanentlyDeniedFailure {
  const CameraPermissionPermanentlyDeniedFailure({required super.raw,required super.stackTrace}) : super(permission: 'Camera');
}

// ── Gallery / Photos ─────────────────────────────────────────────────────────

class GalleryPermissionFailure extends PermissionDeniedFailure {
  const GalleryPermissionFailure({required super.raw,required super.stackTrace}) : super(permission: 'Gallery');
}

class GalleryPermissionPermanentlyDeniedFailure
    extends PermissionPermanentlyDeniedFailure {
  const GalleryPermissionPermanentlyDeniedFailure({required super.raw,required super.stackTrace}) : super(permission: 'Gallery');
}

// ── Location ─────────────────────────────────────────────────────────────────

class LocationPermissionFailure extends PermissionDeniedFailure {
  const LocationPermissionFailure({required super.raw,required super.stackTrace}) : super(permission: 'Location');
}

class LocationPermissionPermanentlyDeniedFailure
    extends PermissionPermanentlyDeniedFailure {
  const LocationPermissionPermanentlyDeniedFailure({required super.raw,required super.stackTrace}) : super(permission: 'Location');
}


// ── Microphone ───────────────────────────────────────────────────────────────

class MicrophonePermissionFailure extends PermissionDeniedFailure {
  const MicrophonePermissionFailure({required super.raw,required super.stackTrace}) : super(permission: 'Microphone');
}

class MicrophonePermissionPermanentlyDeniedFailure
    extends PermissionPermanentlyDeniedFailure {
  const MicrophonePermissionPermanentlyDeniedFailure({required super.raw,required super.stackTrace}) : super(permission: 'Microphone');
}

// ── Contacts ─────────────────────────────────────────────────────────────────

class ContactsPermissionFailure extends PermissionDeniedFailure {
  const ContactsPermissionFailure({required super.raw,required super.stackTrace}) : super(permission: 'Contacts');
}

class ContactsPermissionPermanentlyDeniedFailure
    extends PermissionPermanentlyDeniedFailure {
  const ContactsPermissionPermanentlyDeniedFailure({required super.raw,required super.stackTrace}) : super(permission: 'Contacts');
}

// ── Notifications ─────────────────────────────────────────────────────────────

class NotificationPermissionFailure extends PermissionDeniedFailure {
  const NotificationPermissionFailure({required super.raw,required super.stackTrace}) : super(permission: 'Notification');
}

class NotificationPermissionPermanentlyDeniedFailure
    extends PermissionPermanentlyDeniedFailure {
  const NotificationPermissionPermanentlyDeniedFailure({required super.raw,required super.stackTrace})
      : super(permission: 'Notification');
}

// ── Bluetooth ─────────────────────────────────────────────────────────────────

class BluetoothPermissionFailure extends PermissionDeniedFailure {
  const BluetoothPermissionFailure({required super.raw,required super.stackTrace}) : super(permission: 'Bluetooth');
}

class BluetoothPermissionPermanentlyDeniedFailure
    extends PermissionPermanentlyDeniedFailure {
  const BluetoothPermissionPermanentlyDeniedFailure({required super.raw,required super.stackTrace}) : super(permission: 'Bluetooth');
}

// ── Storage ──────────────────────────────────────────────────────────────────

class StoragePermissionFailure extends PermissionDeniedFailure {
  const StoragePermissionFailure({required super.raw,required super.stackTrace}) : super(permission: 'Storage');
}

class StoragePermissionPermanentlyDeniedFailure
    extends PermissionPermanentlyDeniedFailure {
  const StoragePermissionPermanentlyDeniedFailure({required super.raw,required super.stackTrace}) : super(permission: 'Storage');
}

// ── Phone ────────────────────────────────────────────────────────────────────

class PhonePermissionFailure extends PermissionDeniedFailure {
  const PhonePermissionFailure({required super.raw,required super.stackTrace}) : super(permission: 'Phone');
}

class PhonePermissionPermanentlyDeniedFailure
    extends PermissionPermanentlyDeniedFailure {
  const PhonePermissionPermanentlyDeniedFailure({required super.raw,required super.stackTrace}) : super(permission: 'Phone');
}

// ── Biometric ─────────────────────────────────────────────────────────────────

class BiometricPermissionFailure extends PermissionDeniedFailure {
  const BiometricPermissionFailure({required super.raw,required super.stackTrace}) : super(permission: 'Biometric');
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