# Create Account — Stage 2 Test Matrix

All cases use local fakes. Firebase Auth, Supabase Storage, Firestore, and session persistence are never contacted.

| Behavior | Coverage | Test boundary |
| --- | --- | --- |
| Auth + optional avatar + profile success; account and image IDs/tokens | Existing `create_account_repository_test.dart` | Repository / fake remote source |
| Auth failure, malformed response, partial-token cleanup and thrown transport errors | Existing and added repository tests | Repository / fake remote source |
| Avatar upload failure/empty URL, profile-write rollback and continued cleanup after image-delete failure | Existing and added repository tests | Repository / fake remote source |
| Form validation and verified-phone gate | New handler tests | Cubit / fake repository |
| Successful account result and session writer | New handler tests | Cubit / fake repository and session writer |
| Concurrent submit; disposing the active workflow during a pending request | New handler tests | Cubit / completer-controlled fake |
| Full create-account screen integration, real field widgets, routing, themes, accessibility and responsive layouts | Not covered by this Stage 2 slice; shared field validators are covered by `auth_form_widgets_test.dart` | Needs a dedicated feature widget-test harness |
| Awaiting `CreateAccountCubit.close()` directly after the form workflow | Not covered; the widget test stalled while the parent awaited its first child form Cubit close, cause not established | Needs focused lifecycle investigation |
| Firebase/Supabase live configuration, rules, billing, and physical picker behavior | Not covered in Stage 2 | Requires separately authorized live/device validation |
