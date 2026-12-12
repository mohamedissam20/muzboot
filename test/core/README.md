# Core regression tests

Run the deterministic cross-cutting core suite with:

```powershell
flutter test test/core
```

The suite uses in-memory fakes and mocked platform channels. It does not call a
live API, access real credentials, request device permissions, open the system
image picker, or access real GPS hardware.

## Coverage map

- `failures/failure_mapping_test.dart` checks common exception mapping, raw
  causes, supported HTTP statuses, and known server response codes.
- `router/route_animation_test.dart` checks reveal clipping, animation flag
  reset on completion and dismissal, and the configured transition duration.
- `services/local/local_storage_services_test.dart` checks supported cache
  values, missing and invalid values, secure-storage CRUD, and platform errors.
- `services/local/platform_services_test.dart` checks permission decisions,
  disabled and denied location outcomes, and image-picker permission gating.
- `services/local/sqlite_services_test.dart` checks schema validation, safe
  identifiers and values, opening and closing, upgrades, explicit migrations,
  transactions, CRUD, and provider error mapping.
- `services/remote/dio_helper_test.dart` checks content-type defaults,
  caller options, and result-based request failures.
- `services/remote/token_manager_interceptor_test.dart` checks token and API-key
  selection, validation, refresh coalescing, request replay, and multipart
  replay protection.
- `services/remote/sse_service_test.dart` checks generic SSE parsing and the
  Firebase adapter's event-shape validation. Reconnect cancellation also has a
  separate fake-stream test in `test/conversations/data/sse_streaming_test.dart`.
- `components/shared_components_test.dart` checks loading, retry, back
  confirmation, image-empty state, shared button behavior, text-field wiring,
  and shake animation lifecycle.
- `utils/app_constants_test.dart` and `utils/input_formatters_test.dart` check
  UI state equality, input normalization, and the currently supported
  validators.
- `utils/common_utils_test.dart` checks Arabic text detection, digit
  normalization, and country-aware mobile number parsing.

Native keystore behavior, platform permission configuration, real camera and
gallery flows, GPS behavior on device, live network behavior, and visual QA on
physical screen sizes still require the consuming app's device-level validation.
