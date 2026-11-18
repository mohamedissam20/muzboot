# Reset Password — Stage 2 matrix

All external calls are deterministic. Firebase requests use a local Dio HTTP
adapter or a fake `RemoteDataSourceAbstraction`; no real email, Firebase
account, credential, or service endpoint is contacted.

| Area | Cases | Test file | Result |
| --- | --- | --- | --- |
| Remote request | POST path, request body, configured Firebase key, absent authorization header | `reset_password_data_test.dart` | Passed |
| Network failures and cancellation | Shared 503 mapping; already-cancelled request never reaches the adapter | `reset_password_data_test.dart` | Passed |
| Repository result | Valid response with optional `requestType`, exact payload, cancellation-token forwarding, original Failure propagation | `reset_password_data_test.dart` | Passed |
| Malformed response | Null/non-map body, missing or wrong email, empty email, wrong or mistyped request type map to `InvalidResponseFailure` | `reset_password_data_test.dart` | Passed |
| Use case | Forwards email and token and preserves the repository result | `reset_password_data_test.dart` | Passed |
| Cubit workflow | Success, offline Failure, retry with a new token, duplicate suppression | `reset_password_feature_test.dart` | Passed |
| Lifecycle and stale results | Cubit close cancels the active request; late result after close does not change state | `reset_password_feature_test.dart` | Passed |
| UI and navigation | Success/failure copy, retry action, back-to-sign-in route, back remains usable during loading and cancels the request | `reset_password_feature_test.dart` | Passed |
| Theme, layout, accessibility | Light/dark themes, narrow viewport with keyboard inset, button semantics, no widget exceptions | `reset_password_feature_test.dart` | Passed |
| Dependency injection | Repository override precedence, remote-source override without Dio, default Dio-to-Cubit graph, fresh Cubit instances | `reset_password_dependency_injection_test.dart` | Passed |
| Concurrency | Sending is one POST workflow; parallel requests do not apply. Duplicate submission is covered above. | `reset_password_feature_test.dart` | Not applicable |
| Permissions | No permission-gated behavior exists in this feature. | — | Not applicable |
| Live service / device | Firebase delivery, device network interruption, background/resume | Stage 3 only | Not run |

## Run result

`flutter test --no-pub --concurrency=1 test/authentication/reset_password` —
passed, 18 tests.

The seven affected authentication suites were also run together:
`flutter test --no-pub --concurrency=1 test/authentication/verification_repositories_test.dart test/authentication/email_verification_data_source_test.dart test/authentication/auth_remote_requests_test.dart test/authentication/check_email_and_send_verification_dependency_injection_test.dart test/authentication/check_email_and_send_verification_widgets_test.dart test/authentication/forget_password_feature_test.dart test/authentication/verification_handlers_test.dart` — passed, 81 tests.

The first Reset Password run exposed a semantics-handle cleanup issue in the
new widget tests. The tests now unmount the screen and dispose the handle; both
light and dark cases passed on the rerun. All network behavior used local fakes
or a Dio adapter. Device-level delivery, network interruption, and lifecycle
checks remain Stage 3 work.
