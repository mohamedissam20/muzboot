# Google Maps and Location — Stage 2 Test Matrix

All geocoding, profile writes, permissions, and location reads use fakes. These tests do not contact Nominatim, Firestore, Google Maps, or platform location services.

| Behavior | Coverage | Test boundary |
| --- | --- | --- |
| Reverse geocoding and place search parse valid data, reject malformed coordinates and payloads, and preserve provider failures | Repository tests | Fake remote source; no live service |
| Profile writes contain only the expected address fields and propagate write failures | Repository tests | Fake remote source |
| Permission adapter delegates to the shared permission service; location adapter delegates to the shared device helper | Local data-source tests | Fake permission service and location helper |
| Permission denial prevents a GPS read; granted permission maps a fake device position into domain coordinates | Repository tests | Fake local data source |
| Polygon accepts inside/edge points, handles a polygon crossing the international date line, and blocks outside search results, invalid coordinates, and insufficient zoom | Map-handler tests | Fake repository and explicit boundaries |
| Reverse-geocode failures recover on a later attempt; stale results and results after disposal are ignored | Map-handler tests | Completer-controlled fake repository |
| Disabled service, retryable denial, and permanent denial produce the correct UI states; newer GPS requests win | Map-handler tests | Fake repository; no OS prompt |
| Location selection can skip remote updates; duplicate profile writes are suppressed; a failed write can be retried | Map-handler tests | Fake repository and mocked toast channel |
| Blank/short searches validate locally; new searches cancel stale ones; disposal cancels pending work | Search Cubit tests | Completer-controlled repository fake |
| Search failures show a retry action and recover; selection returns its complete result through navigation | Search widget tests | Fake repository and in-memory GoRouter |
| Explicit search submission, search/back tooltips, dark theme, and a small viewport | Search widget tests | Flutter test surface; no live provider |
| GoogleMap native rendering, real OS permission/settings prompts, actual GPS, live provider limits, and device network interruption/recovery | Not covered in Stage 2 | Requires Stage 3 device/provider validation |

Every Stage 2 test uses deterministic fakes or in-memory navigation. No test
contacts Nominatim, Firestore, Google Maps, or platform location services.
