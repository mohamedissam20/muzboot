# Google Maps and location selection

`feature.dart` is the public entry point. Register the feature after the host provides the shared `DioHelper` and `PermissionHandlerService`. The registration function accepts an optional remote data source or repository override for tests and future host transports. `GoogleMapsCubit` is created with an explicit `selectionOnly` route parameter: account creation passes `true`; profile location editing passes `false`.

## Current providers and integration limits

The map widget uses `google_maps_flutter`. Search and reverse geocoding currently call the public OpenStreetMap Nominatim service directly. The app identifies itself as `Muzboot/1.0` and displays OpenStreetMap attribution. Search is submitted explicitly; it is not autocomplete because the public service prohibits client-side autocomplete. The data source spaces requests by at least one second within this app process. Nominatim's limit is across all users of the application, which a Flutter client cannot enforce globally. The endpoint is currently code-configured, so this version also cannot switch providers remotely without an app update. Before production use, add remotely controlled provider configuration and shared rate limiting/caching, or switch to a host-operated provider; keep the domain API stable so the data adapter remains replaceable.

The selected profile location is still persisted by the app through the existing Firestore REST integration. This is a host-specific persistence adapter, not a requirement of the map selection domain flow. A trusted backend can replace it without changing the location selection entity or screen result contract.

## Host integration

- Register shared `DioHelper` and `PermissionHandlerService` before registering this feature.
- Pass `selectionOnly: true` when the caller needs a location result without updating a signed-in user's profile. Pass `false` for profile editing.
- The host owns API keys and platform setup for `google_maps_flutter`, map UI policy, and user/profile persistence.
- Geolocation requires platform permission declarations and runtime permission handling. The feature prompts again after a recoverable denial and opens app settings only for permanent denial.
