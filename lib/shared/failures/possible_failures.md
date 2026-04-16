# Possible Failures Reference

This document lists every `Failure` type the `FailureMapper` can produce, grouped by category.
All types are available via `import 'package:shopping/shared/failures/failures.dart';`

---

## 1. Network & HTTP Failures

Returned during API calls or network-level issues.

### Connectivity Sub-Failures

| Failure | Description | Code |
| :--- | :--- | :--- |
| `NoInternetConnectionFailure` | General catch-all for connection errors. | `NO_INTERNET` |
| `DnsResolutionFailure` | Hostname could not be resolved. | `DNS_RESOLUTION` |
| `ConnectionRefusedFailure` | Remote server actively refused the connection. | `CONNECTION_REFUSED` |
| `NetworkUnavailableFailure` | Network interface is down / no route to host. | `NETWORK_UNAVAILABLE` |
| `SslHandshakeFailure` | General SSL/TLS handshake failed. | `SSL_HANDSHAKE` |
| `BadCertificateFailure` | Specifically for invalid/untrusted SSL certificates. | `BAD_CERTIFICATE` |
| `WifiOnlyRestrictionFailure` | Operation requires Wi-Fi but device is on mobile data. | `WIFI_ONLY` |
| `VpnRequiredFailure` | A VPN connection is required. | `VPN_REQUIRED` |
| `ProxyFailure` | Proxy server rejected or blocked the request. | `PROXY_ERROR` |

### HTTP-Specific Failures

| Failure | Status Code | Code |
| :--- | :---: | :--- |
| `BadRequestFailure` | 400 | `BAD_REQUEST` |
| `UnauthorizedFailure` | 401 | `UNAUTHORIZED` |
| `ForbiddenFailure` | 403 | `FORBIDDEN` |
| `NotFoundFailure` | 404 | `NOT_FOUND` |
| `ConflictFailure` | 409 | `CONFLICT` |
| `PayloadTooLargeFailure` | 413 | `PAYLOAD_TOO_LARGE` |
| `UnsupportedMediaTypeFailure` | 415 | `UNSUPPORTED_MEDIA_TYPE` |
| `UnprocessableEntityFailure` | 422 | `UNPROCESSABLE_ENTITY` |
| `TooManyRequestsFailure` | 429 | `TOO_MANY_REQUESTS` |
| `ServerFailure` | 500+ | `SERVER_ERROR` |
| `ServiceUnavailableFailure` | 503 | `SERVER_ERROR` |

### General Network Failures

| Failure | Description | Code |
| :--- | :--- | :--- |
| `ConnectionTimeoutFailure` | Request, send, or receive timeout. | `CONNECTION_TIMEOUT` |
| `CancelledRequestFailure` | Request was manually cancelled via `CancelToken`. | `REQUEST_CANCELLED` |
| `ServiceBlockedFailure` | Request blocked — usually HTML returned (proxy/firewall). | `SERVICE_BLOCKED` |
| `InvalidResponseFailure` | Server returned a completely unexpected response format. | `INVALID_RESPONSE` |
| `RedirectFailure` | Too many redirects were followed. | `REDIRECT_LOOP` |
| `NetworkFailure` | Fallback for other non-specific network issues. | — |

---

## 2. Authentication Failures (backend-agnostic)

Independent of any backend — works with Firebase, REST, Supabase, etc.

| Failure | Description | Code |
| :--- | :--- | :--- |
| `UnauthenticatedFailure` | User is not logged in and must authenticate first. | `UNAUTHENTICATED` |
| `SessionExpiredFailure` | The session has expired — user needs to log in again. | `SESSION_EXPIRED` |
| `TokenExpiredFailure` | The access token has expired and needs refresh. | `TOKEN_EXPIRED` |
| `RefreshTokenInvalidFailure` | The refresh token is invalid or revoked. | `REFRESH_TOKEN_INVALID` |
| `InvalidCredentialsFailure` | The provided credentials are wrong. | `INVALID_CREDENTIALS` |
| `AccountDisabledFailure` | The user account has been disabled. | `ACCOUNT_DISABLED` |
| `AccountLockedFailure` | Account locked after too many failed attempts. | `ACCOUNT_LOCKED` |
| `EmailNotVerifiedFailure` | The user's email has not been verified. | `EMAIL_NOT_VERIFIED` |
| `PhoneNotVerifiedFailure` | The user's phone number has not been verified. | `PHONE_NOT_VERIFIED` |
| `TwoFactorRequiredFailure` | Two-factor authentication is required. | `TWO_FACTOR_REQUIRED` |
| `InvalidOtpFailure` | OTP / verification code is invalid or expired. | `INVALID_OTP` |
| `BiometricAuthFailure` | Biometric authentication (fingerprint/Face ID) failed. | `BIOMETRIC_AUTH_FAILED` |
| `BiometricNotAvailableFailure` | Biometric auth is not available on this device. | `BIOMETRIC_NOT_AVAILABLE` |
| `SocialAuthFailure` | Sign-in with a third-party provider failed. | `SOCIAL_AUTH_FAILED` |
| `InsufficientRoleFailure` | Account lacks the required role/permission. | `INSUFFICIENT_ROLE` |

---

## 3. Firebase & Firestore Failures

Mapped from `AppFirebaseException` or Firebase REST API responses.

### Firebase Auth

| Failure | Firebase Code |
| :--- | :--- |
| `EmailAlreadyInUseFailure` | `EMAIL_EXISTS` / `email-already-in-use` |
| `WeakPasswordFailure` | `WEAK_PASSWORD` / `weak-password` |
| `InvalidCredentialFailure` | `INVALID_LOGIN_CREDENTIALS` / `invalid-credential` |
| `FirebaseUserDisabledFailure` | `USER_DISABLED` / `user-disabled` |
| `FirebaseUserNotFoundFailure` | `EMAIL_NOT_FOUND` / `user-not-found` |
| `FirebaseTokenExpiredFailure` | `TOKEN_EXPIRED` / `id-token-expired` |
| `FirebaseTooManyRequestsFailure` | `TOO_MANY_ATTEMPTS_TRY_LATER` / `too-many-requests` |
| `FirebaseOperationNotAllowedFailure` | `OPERATION_NOT_ALLOWED` / `operation-not-allowed` |

### Firestore

| Failure | Firebase Code |
| :--- | :--- |
| `FirestorePermissionFailure` | `PERMISSION_DENIED` / `permission-denied` |
| `FirestoreNotFoundFailure` | `NOT_FOUND` / `not-found` |
| `FirestoreAlreadyExistsFailure` | `ALREADY_EXISTS` / `already-exists` |
| `FirestoreUnavailableFailure` | `UNAVAILABLE` / `unavailable` |
| `FirestoreDeadlineExceededFailure` | `DEADLINE_EXCEEDED` / `deadline-exceeded` |
| `FirestoreResourceExhaustedFailure` | `RESOURCE_EXHAUSTED` / `resource-exhausted` |

### Firebase Storage

| Failure | Firebase Code |
| :--- | :--- |
| `StorageObjectNotFoundFailure` | `STORAGE_OBJECT_NOT_FOUND` / `object-not-found` |
| `StorageUnauthorizedFailure` | `STORAGE_UNAUTHORIZED` / `unauthorized` |
| `StorageQuotaExceededFailure` | `STORAGE_QUOTA_EXCEEDED` / `quota-exceeded` |
| `StorageRetryLimitExceededFailure` | `STORAGE_RETRY_LIMIT_EXCEEDED` / `retry-limit-exceeded` |

### Cloud Functions

| Failure | Firebase Code |
| :--- | :--- |
| `FunctionNotFoundFailure` | `FUNCTION_NOT_FOUND` |
| `FunctionInternalFailure` | `FUNCTION_INTERNAL` |

---

## 4. Validation Failures

For forms, input, and business rule validation.

| Failure | Description | Code |
| :--- | :--- | :--- |
| `RequiredFieldFailure` | A required field was left empty. | `REQUIRED_FIELD` |
| `InvalidEmailFailure` | The email address format is invalid. | `INVALID_EMAIL` |
| `InvalidPhoneFailure` | The phone number format is invalid. | `INVALID_PHONE` |
| `InvalidUrlFailure` | The URL format is invalid. | `INVALID_URL` |
| `TooShortFailure` | Value is shorter than the minimum allowed length. | `TOO_SHORT` |
| `TooLongFailure` | Value is longer than the maximum allowed length. | `TOO_LONG` |
| `OutOfRangeFailure` | Numeric value is outside the allowed range. | `OUT_OF_RANGE` |
| `RegexMismatchFailure` | Value does not match required regex pattern. | `REGEX_MISMATCH` |
| `DuplicateValueFailure` | A duplicate where uniqueness is required. | `DUPLICATE_VALUE` |
| `InvalidDateFailure` | Date or time value is invalid or out of range. | `INVALID_DATE` |
| `FieldMismatchFailure` | Two fields that should match do not (e.g. confirm password). | `FIELD_MISMATCH` |
| `InvalidCharactersFailure` | Value contains characters that are not allowed. | `INVALID_CHARACTERS` |
| `InvalidFileTypeFailure` | File extension/MIME type is not among the accepted ones. | `INVALID_FILE_TYPE` |

---

## 5. Permission Failures

Thrown when the app lacks required hardware/system permissions.

| Failure | Permanent Denied Variant |
| :--- | :--- |
| `CameraPermissionFailure` | `CameraPermissionPermanentlyDeniedFailure` |
| `GalleryPermissionFailure` | `GalleryPermissionPermanentlyDeniedFailure` |
| `LocationPermissionFailure` | `LocationPermissionPermanentlyDeniedFailure` |
| `MicrophonePermissionFailure` | `MicrophonePermissionPermanentlyDeniedFailure` |
| `NotificationPermissionFailure` | `NotificationPermissionPermanentlyDeniedFailure` |
| `BluetoothPermissionFailure` | `BluetoothPermissionPermanentlyDeniedFailure` |
| `StoragePermissionFailure` | `StoragePermissionPermanentlyDeniedFailure` |
| `PhonePermissionFailure` | `PhonePermissionPermanentlyDeniedFailure` |
| `ContactsPermissionFailure` | `ContactsPermissionPermanentlyDeniedFailure` |
| `BiometricPermissionFailure` | — |

---

## 6. Cache / Local Storage Failures

Covers SharedPreferences, Hive, SecureStorage, in-memory caches, etc.

| Failure | Description | Code |
| :--- | :--- | :--- |
| `CacheReadFailure` | Failed to read a value from the cache. | `CACHE_READ` |
| `CacheWriteFailure` | Failed to write a value to the cache. | `CACHE_WRITE` |
| `CacheKeyNotFoundFailure` | Requested key is missing from local storage. | `CACHE_KEY_NOT_FOUND` |
| `CacheParseFailure` | Failed to deserialize the cached value. | `CACHE_PARSE` |
| `CacheExpiredFailure` | The cached entry has passed its TTL. | `CACHE_EXPIRED` |
| `CacheEvictionFailure` | Cache was cleared due to size limits / memory pressure. | `CACHE_EVICTION` |
| `CacheInitFailure` | Cache could not be initialised (e.g. Hive box). | `CACHE_INIT` |
| `CacheCorruptedFailure` | Cache data is corrupted. | `CACHE_CORRUPTED` |
| `CacheFullFailure` | Cache storage is full. | `CACHE_FULL` |

---

## 7. Database Failures (SQLite / Hive / local DB)

| Failure | Description | Code |
| :--- | :--- | :--- |
| `DatabaseFailure` | General database error. | — |
| `DatabaseConstraintFailure` | UNIQUE or FOREIGN KEY constraint violated. | `DB_CONSTRAINT` |
| `DatabaseCorruptionFailure` | Database file is corrupted. | `DB_CORRUPTED` |
| `DatabaseMigrationFailure` | Schema migration failed. | `DB_MIGRATION` |
| `DatabaseQueryFailure` | SQL query or operation was malformed. | `DB_QUERY` |
| `DatabaseOpenFailure` | Database file could not be opened. | `DB_OPEN` |
| `DatabaseRecordNotFoundFailure` | Key/record lookup returned no results. | `DB_RECORD_NOT_FOUND` |
| `DatabaseWriteFailure` | Insert/update/delete operation failed. | `DB_WRITE` |
| `DatabaseLockedFailure` | Database is currently locked by another transaction. | `DB_LOCKED` |

---

## 8. File System & Format Failures

| Failure | Description | Code |
| :--- | :--- | :--- |
| `FileNotFoundFailure` | File does not exist. | `FILE_NOT_FOUND` |
| `FilePermissionDeniedFailure` | OS-level file access denied. | `FILE_PERMISSION_DENIED` |
| `DiskFullFailure` | Not enough disk space. | `DISK_FULL` |
| `DirectoryNotFoundFailure` | Required directory does not exist. | `DIRECTORY_NOT_FOUND` |
| `FileLockFailure` | File is locked by another process. | `FILE_LOCKED` |
| `FileWriteFailure` | Failed to write file. | `FILE_WRITE` |
| `FileReadFailure` | Failed to read file. | `FILE_READ` |
| `InvalidPathFailure` | File path is invalid or malformed. | `INVALID_PATH` |
| `JsonParseFailure` | Failed to parse a JSON string. | `JSON_PARSE` |
| `XmlParseFailure` | Failed to parse an XML document. | `XML_PARSE` |
| `CsvParseFailure` | Failed to parse a CSV file. | `CSV_PARSE` |
| `ImageDecodeFailure` | Failed to decode an image from bytes. | `IMAGE_DECODE` |
| `SchemaValidationFailure` | Data does not conform to expected schema. | `SCHEMA_MISMATCH` |
| `UnsupportedEncodingFailure` | Data encoding is not supported. | `UNSUPPORTED_ENCODING` |

---

## 9. Media Failures

| Failure | Description | Code |
| :--- | :--- | :--- |
| `MediaCancelledFailure` | User dismissed the picker without selecting media. | `MEDIA_CANCELLED` |
| `MediaDecodeFailure` | Media file could not be decoded. | `MEDIA_DECODE` |
| `MediaTooLargeFailure` | Selected media exceeds the allowed size limit. | `MEDIA_TOO_LARGE` |
| `UnsupportedMediaFormatFailure` | Media format is not supported by the app. | `MEDIA_UNSUPPORTED_FORMAT` |
| `MediaUploadFailure` | Media upload to server/cloud storage failed. | `MEDIA_UPLOAD` |
| `MediaCropFailure` | Image cropping step failed or was cancelled. | `MEDIA_CROP` |
| `VideoProcessingFailure` | Video encoding/transcoding/thumbnail failed. | `VIDEO_PROCESSING` |
| `AudioFailure` | Audio recording or playback failed. | `AUDIO_FAILURE` |

---

## 10. Location / Maps Failures

| Failure | Description | Code |
| :--- | :--- | :--- |
| `LocationServiceDisabledFailure` | GPS/Location service is turned off. | `LOCATION_SERVICE_DISABLED` |
| `GpsUnavailableFailure` | GPS hardware is not available on this device. | `GPS_UNAVAILABLE` |
| `GeocodingFailure` | Forward/reverse geocoding failed. | `GEOCODING` |
| `LocationAccuracyInsufficientFailure` | Location accuracy is insufficient. | `LOCATION_ACCURACY` |
| `GeofencingFailure` | Geofencing registration/monitoring failed. | `GEOFENCING` |
| `MapLoadFailure` | Map could not be loaded or rendered. | `MAP_LOAD` |
| `RouteCalculationFailure` | Route/directions could not be calculated. | `ROUTE_CALCULATION` |
| `LocationTimeoutFailure` | Real-time location updates timed out. | `LOCATION_TIMEOUT` |

---

## 11. Platform & Device Failures

| Failure | Description | Code |
| :--- | :--- | :--- |
| `MissingPluginFailure` | Flutter plugin not registered for current platform. | `MISSING_PLUGIN` |
| `NativeChannelFailure` | Native/platform channel returned an error. | `CHANNEL_ERROR` |
| `HardwareUnavailableFailure` | Required hardware not present on the device. | `HARDWARE_UNAVAILABLE` |
| `OSRestrictionFailure` | OS or device policy blocked the operation. | `OS_RESTRICTION` |
| `IncompatibleOSVersionFailure` | App version incompatible with OS version. | `INCOMPATIBLE_OS_VERSION` |

---

## 12. Timeout Failures

| Failure | Description | Code |
| :--- | :--- | :--- |
| `TimeoutFailure` | Generic timeout — carries `operation` name and `duration`. | `TIMEOUT` |
| `NetworkTimeoutFailure` | HTTP/network request was not completed in time. | `TIMEOUT` |
| `DatabaseTimeoutFailure` | Database operation exceeded its allowed time. | `TIMEOUT` |

---

## 13. Logic & Data Failures

Mapped from Dart `Error` types.

| Failure | Origin | Code |
| :--- | :--- | :--- |
| `JsonParseFailure` | `FormatException` | `JSON_PARSE` |
| `TypeCastFailure` | `TypeError` | `TYPE_CAST` |
| `ArgumentErrorFailure` | `ArgumentError` | `INVALID_ARGUMENT` |
| `NullArgumentFailure` | Null passed to non-null parameter | `NULL_ARGUMENT` |
| `IndexOutOfBoundsFailure` | `RangeError` | `INDEX_OUT_OF_BOUNDS` |
| `InvalidStateFailure` | `StateError` / `ConcurrentModificationError` | `INVALID_STATE` |
| `OutOfMemoryFailure` | `OutOfMemoryError` | `OUT_OF_MEMORY` |
| `UnknownFailure` | Ultimate fallback for any unhandled exception | `UNKNOWN` |
