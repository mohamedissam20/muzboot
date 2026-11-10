# Check Phone and Send Verification — Stage 2 Test Matrix

All service boundaries use deterministic fakes or a local Dio adapter. No RapidAPI request or production Firestore read is made. Handler/challenge tests cover the current client-side OTP flow; they do not establish server-authoritative phone verification.

| Behavior | Coverage | Test boundary |
| --- | --- | --- |
| International number parsing, localized digits, formatter and country picker | Existing `international_phone_number_test.dart` | Pure Dart / field Cubit |
| Phone existence: available, existing, stale result, network error | Existing `phone_form_field_test.dart` | Fake availability callback |
| OTP single-use, expiry, failed-attempt limit and replacement | Existing `verification_code_challenge_test.dart` | Injected clock |
| Send success/failure, cooldown, local cap, duplicate call and close/cancel | Existing `verification_handlers_test.dart` | Fake repository and completer |
| Request payload and HTTP error mapping | Existing `auth_remote_requests_test.dart` and `verification_repositories_test.dart` | Local Dio adapter / fake source |
| Feature DI override and Cubit resolution without a live Dio source | New dependency-injection test | Fresh GetIt instance / fake remote source |
| Phone OTP screen/router, themes, accessibility and responsive layouts | Not covered in this Stage 2 slice | Needs a dedicated deterministic widget-test harness |
| Live RapidAPI delivery and trusted OTP verification | Not covered in Stage 2 | Requires a trusted backend and separately authorized live validation |
