# Payment PIN — Stage 2 matrix

All provider behavior is exercised with `FakePaymentPinRepository`,
`FakePaymentPinRemoteDataSource`, or a local Dio `HttpClientAdapter`. The tests
do not contact Firestore or use a real account, credential, or payment PIN.

| Area | Cases | Test file | Result |
| --- | --- | --- | --- |
| Remote request | PATCH method, document path, field mask, Firestore string encoding, token forwarding | `payment_pin_data_test.dart` | Passed |
| Network and cancellation | Shared Dio maps HTTP 503 to `ServiceUnavailableFailure`; cancelled request maps to `CancelledRequestFailure` without reaching adapter | `payment_pin_data_test.dart` | Passed |
| Repository and use case | Exact payload, original Failure, Unit success, PIN format and user-ID validation, request token forwarding | `payment_pin_data_test.dart` | Passed |
| Workflow | Skip without write, success data update, error and retry, duplicate suppression, close cancels request, late result ignored | `payment_pin_feature_test.dart` | Passed |
| Widgets and navigation | Skip route, error copy, retry route, six obscured fields, live-region semantics, light/dark themes, narrow viewport | `payment_pin_feature_test.dart` | Passed |
| Dependency injection | Repository override precedence, source override without Dio, default graph, fresh Cubits | `payment_pin_dependency_injection_test.dart` | Passed |
| Malformed provider response | Response body is not consumed by the feature; Firestore success status is the result contract | Covered by Dio adapter tests | Not applicable |
| Parallel requests | One mutating PATCH per user action; duplicates are suppressed | `payment_pin_feature_test.dart` | Covered |
| Permissions and offline recovery | No permission-gated flow; network failure/retry is fake-based | `payment_pin_feature_test.dart` | Device-only network toggle not run |
| Live service and device | Firestore write, device background/resume, physical keyboard/accessibility | Stage 3 | Not run |

## Run result

`flutter test --no-pub --concurrency=1 test/authentication/payment_pin` —
passed, 17 tests. The first run caught a missing state import in the DI test;
after adding it, the full targeted suite passed. The targeted analyzer command
`flutter analyze lib/user/features/authentication/payment_pin lib/user/injection_container.dart lib/user/core/router/routes.dart test/authentication/payment_pin`
reported `No issues found!`. All HTTP behavior used a local adapter. No live
Firestore call or physical-device validation was performed.
