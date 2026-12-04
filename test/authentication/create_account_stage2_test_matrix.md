# Create Account — Stage 2 Test Matrix

All automated cases use local fakes or a recording HTTP adapter. They do not contact Firebase, Supabase, Firestore, session storage, or a messaging provider.

| Behavior | Coverage | Boundary / status |
| --- | --- | --- |
| Firebase Auth payload and malformed/missing response fields | `create_account_repository_test.dart`; `auth_remote_requests_test.dart` | Repository and remote source; covered |
| Firestore profile uses the created Auth UID and ID token; matching profile deletion | `auth_remote_requests_test.dart` | Remote source / recording adapter; covered |
| Optional avatar path is scoped to the created account; empty URL and upload failure | `create_account_repository_test.dart` | Repository / fake remote source; covered |
| Auth, image, or profile creation failures, service-unavailable mapping, and thrown transport errors | `create_account_repository_test.dart`; `auth_remote_requests_test.dart` | Repository and remote source; covered |
| Cleanup ordering and continued cleanup after profile, image, or Auth deletion failure | `create_account_repository_test.dart` | Repository / fake remote source; covered |
| Typed thrown Failure is preserved; other thrown transport errors map to Failure | `create_account_repository_test.dart` | Repository error boundary; covered |
| Required fields, verified phone, country, city, map location, and written-location paths | `create_account_handler_test.dart` | Handler / form fakes; covered |
| Successful creation, remember-me/session write, and success callback data | `create_account_handler_test.dart` | Handler and real feature screen / fake repositories; covered |
| Creation and session persistence failures; thrown session storage exception | `create_account_handler_test.dart` | Handler / fake repositories and toast channel; covered |
| Retry after a recoverable creation failure | `create_account_handler_test.dart` | Handler / sequential fake responses; covered |
| Duplicate submit suppression, pending-request cancellation on handler disposal | `create_account_handler_test.dart` | Handler / completer-controlled fake; covered |
| Narrow dark viewport, larger text scaling, semantics presence, and successful screen flow | `create_account_handler_test.dart` | Widget test with fake services; covered in one dark theme configuration |
| Light-theme screen, full visual snapshot, phone-verification route, image picker, map picker, and accessibility audit | Not covered | Needs additional isolated widget/platform harnesses |
| Awaiting `CreateAccountCubit.close()` while creation is pending | Not covered; the test did not finish while awaiting the parent and child Cubit close sequence. The cancellation contract is covered directly through handler disposal. | Needs focused lifecycle investigation |
| Live provider configuration, security rules, billing, actual verification messages, and physical picker/device behavior | Not covered | Requires separate authorization and Stage 3 device validation |
