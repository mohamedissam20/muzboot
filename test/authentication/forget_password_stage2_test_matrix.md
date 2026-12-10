# Forget Password — Stage 2 matrix

All Forget Password tests use an in-memory fake for the email repository. The selected feature owns no Data or Domain layer, so its tests focus on presentation coordination, the relied Check Email capability, dependency wiring, navigation, and lifecycle. Existing Check Email tests cover its provider and domain seams. No test contacts a live service or sends an email.

| Area | Cases exercised | Evidence | Result |
| --- | --- | --- | --- |
| Previously checked email | Typing an email in the verified cache does not navigate. User pressing Continue opens the reset route. The test checks text-field semantics and a dark theme. | `forget_password_feature_test.dart` | Passed |
| Existence and routing | Existing address opens Check Mail with reset purpose; unknown address stays on the form and never sends; invalid format never reaches the repository. | `forget_password_feature_test.dart`, `email_existence_check_test.dart`, `check_email_and_send_verification_widgets_test.dart` | Passed |
| Failure and retry | A fake offline failure keeps the form available; retry with a successful result proceeds. Each request receives a distinct token and completed requests release their tokens. | `forget_password_feature_test.dart`, `check_email_and_send_verification_widgets_test.dart` | Passed |
| Duplicate calls and lifecycle | The verification button is disabled while a check is pending; a duplicate Cubit call is ignored; closing Forget Password cancels the active request and ignores its late result. | `forget_password_feature_test.dart`, `check_email_and_send_verification_widgets_test.dart` | Passed |
| Dependency injection | Forget Password resolves the owner feature's email Cubit and receives a fresh instance for each screen Cubit. | `forget_password_dependency_injection_test.dart`, `check_email_and_send_verification_dependency_injection_test.dart` | Passed |
| Provider contract and failures | Firestore query shape, existence results, malformed payloads, preserved failures, EmailJS/Firebase request shapes, HTTP mapping, and request cancellation. | `verification_repositories_test.dart`, `email_verification_data_source_test.dart` | Passed |
| Check Mail behavior | Reset-purpose navigation after code verification; send retry, duplicate suppression, cooldown, and Cubit disposal. The combined handler file also runs its phone cases. | `verification_handlers_test.dart`, `verification_code_challenge_test.dart`, `check_email_and_send_verification_widgets_test.dart` | Passed |
| Responsive and accessibility checks | The Forget Password form renders at 280×640 with a simulated keyboard inset and dark theme; the text field exposes text-field semantics. | `forget_password_feature_test.dart` | Passed |
| Permissions and offline device behavior | No permission-gated behavior belongs to this feature. Offline behavior is simulated with a typed failure. | Not applicable / fake repository | Passed as simulated |
| Live service and physical device | Actual email delivery, device network changes, and background/resume. | Stage 3 | Not run |

## Run results

`flutter test --no-pub --concurrency=1 test/authentication/forget_password_feature_test.dart test/authentication/forget_password_dependency_injection_test.dart test/authentication/check_email_and_send_verification_widgets_test.dart test/authentication/check_email_and_send_verification_dependency_injection_test.dart test/authentication/email_existence_check_test.dart test/authentication/verification_handlers_test.dart test/authentication/verification_repositories_test.dart test/authentication/email_verification_data_source_test.dart test/authentication/verification_code_challenge_test.dart` ran **65 tests across 9 files; all passed**.

`dart analyze --fatal-infos lib/user/modules/authentication/features/forget_password test/authentication/forget_password_feature_test.dart test/authentication/forget_password_test_fakes.dart test/authentication/forget_password_dependency_injection_test.dart` reported **no issues**.

The verified-email regression test failed before the fix because entering a cached verified address navigated to Check Mail before the user pressed Continue. Forget Password now only mirrors loading state; the relied email widget owns the Continue and Check Mail navigation effects.

The route destinations are deterministic test routes, and all repository responses are fake values. This evidence does not cover real email delivery or physical-device behavior.
