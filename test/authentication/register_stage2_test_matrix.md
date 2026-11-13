# Register — Stage 2 Test Matrix

All external behavior in these tests is controlled by fakes or a recording Dio adapter. The suite does not contact Firebase, Supabase, Firestore, or any live service.

| Behavior | Coverage | Test boundary |
| --- | --- | --- |
| Missing forms and invalid fields stop sign-in | `register_login_handler_test.dart` | Handler / widget forms |
| Email is trimmed; password is sent unchanged; successful login loads profile and favorites before session persistence | `register_login_handler_test.dart` | Handler / fake repositories |
| Remember Me true and false persist the expected preference while both retain the refresh token and mark the session logged in | `register_login_handler_test.dart`, `register_preference_repository_test.dart` | Handler and repository / fakes |
| Authentication, profile, favorites, cleanup, and session-persistence failures stop navigation | `register_login_handler_test.dart` | Handler / fake repositories |
| Missing profile triggers orphaned Auth cleanup; storage cleanup failure blocks Auth deletion | `register_login_handler_test.dart`, `login_without_document_repository_test.dart` | Handler and repository / fake remote source |
| Retry after a failed sign-in; duplicate submissions; cancellation on close during sign-in, profile, and favorites requests | `register_login_handler_test.dart` | Handler / completer-controlled fakes |
| Firebase sign-in response parsing, malformed response, HTTP/network error mapping, request cancellation, and storage access headers | `login_without_document_repository_test.dart`, `auth_remote_requests_test.dart` | Repository and remote source / fake Dio adapter |
| Recursive image listing, page offsets, empty and missing folders, malformed entries and paths, duplicate names/pages, idempotent deletion, and blocking Auth deletion after cleanup failure | `login_without_document_repository_test.dart` | Repository / recording fake remote source |
| Tab changes, loading lockout, guest control, valid-email verification control, light/dark rendering, and a narrow viewport | `register_widgets_test.dart` | Widget / fake Cubit |
| Navigation state is distinct from loading; `RegisterScreen` listener requests a reset to Home with the loaded user data | `register_states_test.dart`, `register_login_handler_test.dart`, `register_widgets_test.dart` | State, handler, and widget / static route reset state |
| Register-owned dependencies are registered; Core-owned Get User and Get Likes use cases are not duplicated by Register DI | `register_dependency_injection_test.dart` | DI / isolated GetIt instance |
| Actual GoRouter rebuild into Home, physical-device behavior, full accessibility audit, and live provider rules | Not exercised in Stage 2 | Requires app-level/device or separately authorized live validation |

The repository and handler tests verify the selected Register workflow only. Create Account has its own Stage 2 matrix and is outside this feature slice.

## Verification

- Targeted Register and auth remote-request suite: 58 tests passed.
- `dart analyze` on the six changed Dart test files: no issues found.
- `git diff --check`: passed.
- No live services or physical devices were used.
