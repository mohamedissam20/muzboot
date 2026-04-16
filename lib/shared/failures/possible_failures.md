# Possible Failures

This document lists all the custom [Failure] types that [FailureMapper] can return. These failures represent domain-specific errors mapped from various exceptions (Dio, Firebase, Platform, etc.).

## 1. Network & Connectivity Failures
Returned during API calls or network-level issues.

| Failure | Description | Code |
| :--- | :--- | :--- |
| `NoInternetConnectionFailure` | General catch-all for connection errors. | `NO_INTERNET` |
| `DnsResolutionFailure` | Hostname could not be resolved (e.g. check internet/DNS). | `DNS_RESOLUTION` |
| `ConnectionRefusedFailure` | Remote server active refused the connection. | `CONNECTION_REFUSED` |
| `NetworkUnavailableFailure` | Network interface is down or "No route to host". | `NETWORK_UNAVAILABLE` |
| `SslHandshakeFailure` | General SSL/TLS handshake failed. | `SSL_HANDSHAKE` |
| `BadCertificateFailure` | Specifically for invalid/untrusted SSL certificates. | `BAD_CERTIFICATE` |
| `ConnectionTimeoutFailure` | Request, Send, or Receive timeout. | `CONNECTION_TIMEOUT` |
| `CancelledRequestFailure` | Request was manually cancelled via `CancelToken`. | `REQUEST_CANCELLED` |
| `ServiceBlockedFailure` | Request blocked (often returns HTML, likely a proxy/firewall). | `SERVICE_BLOCKED` |
| `InvalidResponseFailure` | The server returned a completely unexpected response format. | `INVALID_RESPONSE` |

### HTTP-Specific Failures
| Failure | Status Code |
| :--- | :--- |
| `BadRequestFailure` | 400 |
| `UnauthorizedFailure` | 401 |
| `ForbiddenFailure` | 403 |
| `NotFoundFailure` | 404 |
| `ConflictFailure` | 409 |
| `PayloadTooLargeFailure` | 413 |
| `UnsupportedMediaTypeFailure` | 415 |
| `TooManyRequestsFailure` | 429 |
| `ServerFailure` | 500+ |
| `ServiceUnavailableFailure` | 503 |
| `NetworkFailure` | Fallback for other non-specific network issues. |

## 2. Firebase & Firestore Failures
Mapped from `FirebaseException` or Firebase REST API responses.

| Failure | Description | Primary Code |
| :--- | :--- | :--- |
| `FirebaseFailure` | Generic wrapper for Firebase errors with human-readable messages. | (Varies) |
| `FirestoreAlreadyExistsFailure` | Thrown when attempting to create a document that exists. | `ALREADY_EXISTS` |

## 3. Permission Failures
Thrown when the app lacks required hardware/system permissions.

| Failure |
| :--- |
| `CameraPermissionFailure` |
| `GalleryPermissionFailure` |
| `LocationPermissionFailure` |
| `MicrophonePermissionFailure` |
| `NotificationPermissionFailure` |
| `BluetoothPermissionFailure` |

## 4. System & Device Failures
Related to file system, platform channels, or caching.

| Failure | Category |
| :--- | :--- |
| `FileSystemFailure` | General file operation error. |
| `FileNotFoundFailure` | File or directory does not exist. |
| `FilePermissionDeniedFailure` | Lack of OS-level file access permissions. |
| `DiskFullFailure` | No space left on device. |
| `PlatformFailure` | Error from a native platform channel. |
| `MissingPluginFailure` | Flutter plugin not properly registered. |
| `CacheKeyNotFoundFailure` | Requested key is missing from local storage/cache. |
| `TimeoutFailure` | Generic `TimeoutException` (non-network). |
| `DatabaseFailure` | Error from the underlying database (e.g. SQLite). |
| `DatabaseConstraintFailure` | Database constraint violation (e.g. Unique/Foreign Key). |

## 5. Logic & Data Failures
Mapped from Dart `Error` types or formatting issues.

| Failure | Origin |
| :--- | :--- |
| `JsonParseFailure` | Malformed JSON or `FormatException`. |
| `TypeCastFailure` | `TypeError` (e.g. trying to cast double to int). |
| `ArgumentErrorFailure` | Invalid arguments passed to a function. |
| `IndexOutOfBoundsFailure` | `RangeError` (trying to access list item that doesn't exist). |
| `InvalidStateFailure` | `StateError` or `ConcurrentModificationError`. |
| `OutOfMemoryFailure` | The device ran out of RAM. |
| `UnknownFailure` | Ultimate fallback for any unhandled exception. |
