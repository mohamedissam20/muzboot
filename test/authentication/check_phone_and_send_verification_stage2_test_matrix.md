# Check Phone and Send Verification — Stage 2 Test Matrix

All service boundaries use deterministic fakes or a local Dio adapter. No RapidAPI request or production Firestore read is made. Handler/challenge tests cover the current client-side OTP flow; they do not establish server-authoritative phone verification.

| Behavior | Coverage | Test boundary |
| --- | --- | --- |
| International number parsing, localized digits, formatter and country picker | `international_phone_number_test.dart`, `phone_form_field_test.dart` | Pure Dart / field Cubit and widget tests |
| Phone existence: available, existing, stale result, network error, retry after number edit | `phone_form_field_test.dart` | Fake availability callback and completers |
| OTP single-use, expiry, failed-attempt limit and replacement | Existing `verification_code_challenge_test.dart` | Injected clock |
| Send success/failure/retry, blank input, cooldown, local cap, duplicate call and close/cancel | `verification_handlers_test.dart` | Fake repository and completer |
| Request payload, Firestore malformed data and provider HTTP errors | `auth_remote_requests_test.dart`, `verification_repositories_test.dart` | Local Dio adapter / fake source |
| Feature DI override and Cubit resolution without a live Dio source | `check_phone_and_send_verification_dependency_injection_test.dart` | Fresh GetIt instance / fake repository |
| OTP screen, inline error, successful route pop, light/dark theme, narrow viewport, keyboard inset and text-field semantics | `check_phone_and_send_verification_widgets_test.dart` | Widget test / fake repository |
| Live RapidAPI delivery and trusted OTP verification | Not covered in Stage 2 | Requires a trusted backend and separately authorized live validation |

## Run result

The sequential verification suite ran with `flutter test --no-pub --concurrency=1`: **90 tests passed across 12 files**, including the five registration integration tests used by email verification. The phone stale-response test initially exposed that a cancelled lookup prevented a new lookup from starting; the request identity guard was fixed and the test now passes. Targeted `dart analyze` reported no issues. No live service or device flow was exercised.
