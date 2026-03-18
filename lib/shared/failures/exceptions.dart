/// Single import for all custom exceptions in the failures package.
///
/// Usage:
/// ```dart
/// import 'package:shopping/shared/failures/exceptions.dart';
/// ```
library exceptions;

// ── Database ──────────────────────────────────────────────────────────────────
export 'sqflite_failures.dart' show DatabaseException;

// ── Firebase (custom) ─────────────────────────────────────────────────────────
export 'firebase_failures.dart' show FirebaseException;

// ── Permissions ───────────────────────────────────────────────────────────────
export 'permission_failures.dart' show
    CameraPermissionException,
    GalleryPermissionException,
    LocationPermissionException,
    MicrophonePermissionException,
    NotificationPermissionException,
    BluetoothPermissionException;

// ── Key / Cache ───────────────────────────────────────────────────────────────
export 'key_not_found.dart' show KeyNotFoundException;
