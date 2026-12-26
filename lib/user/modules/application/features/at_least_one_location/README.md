# At Least One Location feature

This feature owns the optional post-authentication location step, including
remote save/skip operations and the locally persisted selected-place draft.
Its single repository coordinates the feature's remote and SQLite data sources.
After a successful save or skip, removing the local draft is best-effort and
does not change the remote operation's result.

Register it with `registerAtLeastOneLocationFeatureDependencies` after the host
registers `DioHelper` and initializes `SQLiteDatabaseService`. The host supplies
the authenticated user, owns route transitions, and provides the Google Maps
selection feature. Remote writes use the existing `user-profile` Edge Function;
the server and database transaction remain host Supabase responsibilities.
