import 'package:shopping/user/core/failures/argument_error_failure.dart';
import 'package:shopping/user/core/failures/auth_failures.dart';
import 'package:shopping/user/core/failures/cache_failures.dart';
import 'package:shopping/user/core/failures/connectivity_failures.dart';
import 'package:shopping/user/core/failures/dio_failures.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/failures/firebase_failures.dart';
import 'package:shopping/user/core/failures/format_and_file_system_failures.dart';
import 'package:shopping/user/core/failures/image_failure.dart';
import 'package:shopping/user/core/failures/location_failures.dart';
import 'package:shopping/user/core/failures/permission_failures.dart';
import 'package:shopping/user/core/failures/platform_failure.dart';
import 'package:shopping/user/core/failures/sqflite_failures.dart';
import 'package:shopping/user/core/failures/timeout_failure.dart';
import 'package:shopping/user/core/failures/unknown_failure.dart';
import 'package:shopping/user/core/failures/validation_failures.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Failure Type Extensions
//
// Provides semantic boolean getters so call-sites never need to write verbose
// `failure is SomeSpecificFailure` type checks all over the codebase.
//
// Import via the barrel:
//   import 'package:shopping/shared/failures/failures.dart';
// ─────────────────────────────────────────────────────────────────────────────

extension FailureX on Failure {
  // ── Transport / Network ────────────────────────────────────────────────────

  /// Returns `true` if this is any network or HTTP-level failure.
  bool get isNetworkError => this is NetworkFailure;

  /// Returns `true` if this is a transport/connectivity failure
  /// (no internet, DNS, SSL, refused connection, etc.).
  bool get isConnectionError => this is ConnectivityFailure;

  // ── Auth ───────────────────────────────────────────────────────────────────

  /// Returns `true` if this is any authentication or authorisation failure.
  bool get isAuthError => this is AuthFailure;

  // ── Firebase ───────────────────────────────────────────────────────────────

  /// Returns `true` if this is a Firebase/Firestore/Storage failure.
  bool get isFirebaseError => this is FirebaseFailure;

  // ── Database ───────────────────────────────────────────────────────────────

  /// Returns `true` if this is a local-database failure (SQLite, Hive, etc.).
  bool get isDatabaseError => this is DatabaseFailure;

  // ── Cache ──────────────────────────────────────────────────────────────────

  /// Returns `true` if this is a cache / local-storage failure.
  bool get isCacheError => this is CacheFailure;

  // ── Validation ─────────────────────────────────────────────────────────────

  /// Returns `true` if this is a form or business-rule validation failure.
  bool get isValidationError => this is ValidationFailure;

  // ── Permissions ────────────────────────────────────────────────────────────

  /// Returns `true` if this is a hardware/system permission failure.
  bool get isPermissionError => this is PermissionFailure;

  // ── Data / Format ──────────────────────────────────────────────────────────

  /// Returns `true` if this is a data-processing failure
  /// (null safety, type mismatch, JSON / XML parsing, etc.).
  bool get isDataError =>
      this is JsonParseFailure ||
      this is TypeCastFailure ||
      this is FormatFailure;

  // ── Media ──────────────────────────────────────────────────────────────────

  /// Returns `true` if this is a media/image/video/audio failure.
  bool get isMediaError => this is MediaFailure;

  // ── Location ───────────────────────────────────────────────────────────────

  /// Returns `true` if this is a location / maps / GPS failure.
  bool get isLocationError => this is LocationFailure;

  // ── Timeout ────────────────────────────────────────────────────────────────

  /// Returns `true` if this is a timeout failure (network or otherwise).
  bool get isTimeoutError => this is TimeoutFailure;

  // ── Platform ───────────────────────────────────────────────────────────────

  /// Returns `true` if this is a platform-channel or native-plugin failure.
  bool get isPlatformError => this is PlatformFailure;

  // ── Unknown ────────────────────────────────────────────────────────────────

  /// Returns `true` if this failure could not be classified into a known type.
  bool get isUnknownError => this is UnknownFailure;

  // ── Retry hint ─────────────────────────────────────────────────────────────

  /// Returns `true` if the operation that caused this failure is safe to retry.
  ///
  /// Use this in retry policies to avoid pointlessly retrying failures that
  /// are deterministic (e.g. validation errors, auth errors).
  bool get isRetryable => switch (this) {
    // Network issues are transient — always worth retrying
    ConnectivityFailure() => true,
    NetworkTimeoutFailure() => true,
    ServiceUnavailableFailure() => true,
    // Too many requests — do NOT retry immediately (respect back-off)
    TooManyRequestsFailure() => false,
    // Generic network errors may be transient
    NetworkFailure() => true,
    // Everything else is deterministic — do not retry
    _ => false,
  };
}
