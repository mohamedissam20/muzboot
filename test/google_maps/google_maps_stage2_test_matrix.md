# Google Maps and Location — Stage 2 Test Matrix

All geocoding, profile writes, permissions, and location reads use fakes. These tests do not contact Nominatim, Firestore, Google Maps, or platform location services.

| Behavior | Coverage | Test boundary |
| --- | --- | --- |
| Search/reverse-geocode parsing, coordinate validation, malformed payloads, address fallback | New repository tests | Fake remote source |
| Firestore location payload and update-mask fields | New repository test | Fake remote source |
| Permission denial prevents a location read; granted permission forwards the result | New repository tests | Fake permission service and remote source |
| New search wins over stale response; short/blank query makes no request | New Cubit tests | Completer-controlled repository fake |
| Typing does not request results; explicit submit; result selection emits a typed map position | New search widget/Cubit tests | Fake repository; no live provider or navigation |
| Reverse-geocode stale response, range/zoom gates, explicit selection mode | New map-handler tests | Fake repository; deterministic Fayoum coordinates |
| GoogleMap native rendering, real OS permission prompts, real location and live provider limits | Not covered in Stage 2 | Requires Stage 3 device/provider validation |
