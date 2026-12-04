# Check email and send verification — Stage 2 matrix

All external service boundaries use repository fakes or a local Dio adapter. No test sends an email, performs a live Firestore/Firebase request, or uses a real account.

| Area | Cases | Deterministic coverage | Result |
| --- | --- | --- | --- |
| Email existence | Empty result, document result, exact Firestore query, malformed top-level/list/document data, propagated remote failure | `verification_repositories_test.dart` | Passed |
| Verification email | Six-digit code and template mapping; EmailJS request shape, provider HTTP failure, cancellation, malformed 2xx response | `verification_repositories_test.dart`, `email_verification_data_source_test.dart`, `auth_remote_requests_test.dart` | Passed |
| Password reset email | Ownership and adapters moved to Reset Password; Firebase request body and key, `Unit` success, propagated failure, and migrated call sites verified | `verification_repositories_test.dart`, `email_verification_data_source_test.dart`, `auth_remote_requests_test.dart`, `reset_password` suite | Passed after move |
| Validation and code boundaries | Blank recipient, incomplete code, incorrect code, expiry, five failed attempts, replaced challenge | `verification_handlers_test.dart`, `verification_code_challenge_test.dart` | Passed |
| Retry and duplicate submissions | Retry after a failure, concurrent send suppression, resend cooldown, five-send limit, duplicate email-existence call suppression | `verification_handlers_test.dart`, `check_email_and_send_verification_widgets_test.dart` | Passed |
| Cancellation and lifecycle | Cancel in-flight send on Cubit close, discard late send/query results, decrement and dispose resend timer | `verification_handlers_test.dart`, `check_email_and_send_verification_widgets_test.dart` | Passed |
| Navigation and UI | Signup vs password-reset routing, preverified direct continuation, busy/error states, field semantics, narrow dark viewport with keyboard insets | `check_email_and_send_verification_widgets_test.dart`, `register_widgets_test.dart` | Passed |
| DI integration | Repository override, remote-source override, host-owned conditional field factory, feature Cubit/use-case registrations | `check_email_and_send_verification_dependency_injection_test.dart` | Passed |
| Offline recovery | Simulated `Failure` response blocks navigation and allows retry | `verification_handlers_test.dart`, `check_email_and_send_verification_widgets_test.dart` | Passed |
| Permissions | No permission-gated behavior exists in this feature | Not applicable | Not applicable |
| Live-service/device flows | Real email delivery, actual offline/online transitions, app background/resume | Stage 3 only; not exercised in this stage | Not run |

## Run result

`flutter test --no-pub --concurrency=1` ran the verification suite across eleven files: **85 tests passed**. `flutter test --no-pub --concurrency=1 test/authentication/register_widgets_test.dart` added **5 passing registration integration tests**. Combined, **90 tests passed across 12 files**. Targeted `dart analyze` over the changed phone field handler and verification test files reported **no issues**. These fake tests do not cover live delivery or real-device network/background behavior.
