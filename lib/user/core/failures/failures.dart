/// Single import for the entire failures package.
///
/// Usage:
/// ```dart
/// import 'package:shopping/shared/failures/failures.dart';
/// ```
library;

// ── Base ──────────────────────────────────────────────────────────────────────
export 'failure_abstract_class.dart';

// ── Type Extensions ───────────────────────────────────────────────────────────
export 'failure_extensions.dart';

// ── Network / HTTP ────────────────────────────────────────────────────────────
export 'dio_failures.dart';

// ── Firebase ─────────────────────────────────────────────────────────────────
export 'firebase_failures.dart' hide AppFirebaseException;

// ── Database (SQLite / Hive / etc.) ──────────────────────────────────────────
export 'sqflite_failures.dart' hide DatabaseException;

// ── File System & Serialization ───────────────────────────────────────────────
export 'format_and_file_system_failures.dart';

// ── Platform ──────────────────────────────────────────────────────────────────
export 'platform_failure.dart';

// ── Permissions ───────────────────────────────────────────────────────────────
export 'permission_failures.dart'
    hide
        CameraPermissionException,
        GalleryPermissionException,
        LocationPermissionException,
        MicrophonePermissionException,
        NotificationPermissionException,
        BluetoothPermissionException;

// ── Media / Image ─────────────────────────────────────────────────────────────
export 'image_failure.dart';

// ── Auth ──────────────────────────────────────────────────────────────────────
export 'auth_failures.dart';

// ── Validation ────────────────────────────────────────────────────────────────
export 'validation_failures.dart';

// ── Cache / Local Storage ─────────────────────────────────────────────────────
export 'cache_failures.dart';

// ── Connectivity ─────────────────────────────────────────────────────────────
export 'connectivity_failures.dart';

// ── Location / Maps ───────────────────────────────────────────────────────────
export 'location_failures.dart';

// ── Timeout ───────────────────────────────────────────────────────────────────
export 'timeout_failure.dart';

// ── Memory ────────────────────────────────────────────────────────────────────
export 'out_of_memory_failure.dart';

// ── Arguments / State ─────────────────────────────────────────────────────────
export 'argument_error_failure.dart';

// ── Unknown ───────────────────────────────────────────────────────────────────
export 'unknown_failure.dart';
