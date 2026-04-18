// ── Database ──────────────────────────────────────────────────────────────────
export 'sqflite_failures.dart' show DatabaseException;

// ── Firebase (custom) ─────────────────────────────────────────────────────────
export 'firebase_failures.dart' show AppFirebaseException;

// ── Permissions ───────────────────────────────────────────────────────────────
export 'permission_failures.dart'
    show
        CameraPermissionException,
        GalleryPermissionException,
        LocationPermissionException,
        MicrophonePermissionException,
        NotificationPermissionException,
        BluetoothPermissionException;

// ── Key / Cache ───────────────────────────────────────────────────────────────
export 'key_not_found.dart' show KeyNotFoundException;
