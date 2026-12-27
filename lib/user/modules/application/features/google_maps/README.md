# Google Maps and location selection

This feature is owned by the Application module. `ApplicationRoutes` owns the
map and place-search routes, and Application dependency registration wires the
feature after the shared `DioHelper` and `PermissionHandlerService` are ready.
Its remote source, local source, and repository remain replaceable without
changing the feature's Domain or Presentation contracts.

## Shared map behavior

- The picker opens at a supplied `initialLocation`, or at a world view when no
  location is supplied. Search and current-location controls are available
  from either starting point.
- Users can search by place or address, move the map pin, use the device's
  current position, and choose standard, satellite, terrain, or hybrid map
  styles.
- Search is submitted explicitly. Search results carry both their coordinates
  and display name back to the map, avoiding a second reverse-geocoding request
  just to restore the selected result.
- A map selection has no geographic restriction by default. Pass an optional
  `MapSelectionBoundaryEntity` to restrict a particular flow to a polygon. The
  existing Fayoum polygon is available as
  `MapSelectionBoundaryPresets.fayoumDeliveryArea`.
- Selection boundaries are a client-side interaction rule. A trusted order or
  delivery service must validate the same service area before accepting an
  order; a modified client can bypass the map check.

Example route extra:

```dart
{
  'initialLocation': null,
  'dontUpdateRemotely': true,
  'selectionBoundary': MapSelectionBoundaryPresets.fayoumDeliveryArea,
}
```

Leave `selectionBoundary` out for an unrestricted map. For a different service
area, build a `MapSelectionBoundaryEntity` from its polygon points and pass it
through the same route extra.

```dart
MapSelectionBoundaryEntity(
  points: const [
    LocationCoordinatesEntity(latitude: 29.0, longitude: 30.0),
    LocationCoordinatesEntity(latitude: 29.5, longitude: 30.0),
    LocationCoordinatesEntity(latitude: 29.5, longitude: 30.5),
    LocationCoordinatesEntity(latitude: 29.0, longitude: 30.5),
  ],
)
```

`GoogleMapsCubit` also accepts `dontUpdateRemotely`: account creation uses
`true` to return a location without changing a signed-in profile; profile
editing uses `false` to save the selected address before returning it. The
profile write is host-specific Firestore integration in the current remote
adapter. A different host should inject its own `GoogleMapsRepoAbstraction`
implementation instead of reusing this Firestore mapping.

## Providers and integration limits

The map canvas is provided by `google_maps_flutter`. Search and reverse
geocoding currently use the public OpenStreetMap Nominatim service, identify
this app with the `Muzboot/1.0` user agent, and display OpenStreetMap
attribution. The app spaces those requests by one second within a single app
process. This does not enforce Nominatim's application-wide limit across all
users. Its endpoint is currently configured in code, so switching providers
remotely without an app update is still unresolved. Before production growth,
provide remotely switchable provider configuration, shared rate limiting and
caching, or a host-operated geocoding service.

Nominatim's public service does not support autocomplete, so search remains a
submit action. Use a provider that supports autocomplete if the product needs
live suggestions. Keep provider configuration and response mapping in Data so
the public location-selection contract stays stable.

The host owns Google Maps API keys and platform setup, user/profile persistence,
and the decision about which flows have a service-area boundary. Geolocation
requires platform permission declarations and runtime permission handling.
Recoverable permission denial can be retried; permanent denial opens the app
settings when the user chooses to do so.
