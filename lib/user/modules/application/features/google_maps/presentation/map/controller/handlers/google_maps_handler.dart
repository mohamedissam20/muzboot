import 'dart:math' as math;

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/location_failures/location_failures.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/failures/permission_failures/permission_failures.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/location_coordinates_entity.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/map_selection_boundary_entity.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/use_cases/get_place_name_use_case.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/use_cases/get_user_current_position_use_case.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/use_cases/set_user_location_use_case.dart';

import '../google_maps_cubit.dart';
import '../google_maps_states.dart';

class GoogleMapsHandler {
  static const double minimumSelectionZoom = 15;

  final GoogleMapsCubit cubit;
  final GetPlaceNameUseCase getPlaceNameUseCase;
  final GetUserCurrentPositionUseCase getUserCurrentPositionUseCase;
  final UpdateUserLocationUseCase updateUserLocationUseCase;
  final bool dontUpdateRemotely;
  final MapSelectionBoundaryEntity? selectionBoundary;

  GoogleMapsHandler(
    this.cubit, {
    required this.getPlaceNameUseCase,
    required this.getUserCurrentPositionUseCase,
    required this.updateUserLocationUseCase,
    required this.dontUpdateRemotely,
    required this.selectionBoundary,
  });

  CancelToken? reverseGeocodingCancelToken;
  CancelToken? updateLocationCancelToken;
  int currentLocationRequestId = 0;
  int reverseGeocodingRequestId = 0;
  int updateLocationRequestId = 0;
  LocationLatLngAndDisplayNameEntity? pendingSearchedLocation;

  void onCameraMove(CameraPosition position) {
    if (cubit.isClosed) return;

    reverseGeocodingCancelToken?.cancel(
      'Request canceled because the map moved.',
    );
    reverseGeocodingCancelToken = null;
    cubit.zoom = position.zoom;
    cubit.currentLocation = position.target;
    cubit.emit(
      cubit.state.copyWith(
        loadingPlaceName: false,
        canSetLocation: false,
        hintText: 'Moving the map…',
      ),
    );
  }

  Future<void> onCameraIdle({LatLng? initialLocation}) async {
    if (cubit.isClosed) return;

    if (cubit.currentLocation == null) {
      final bool hasInitialLocation = initialLocation != null;
      cubit.initialCameraPosition = CameraPosition(
        target: initialLocation ?? const LatLng(0, 0),
        zoom: hasInitialLocation ? 16 : 2,
      );
      onCameraMove(cubit.initialCameraPosition!);
    }

    final LatLng? currentLocation = cubit.currentLocation;
    if (currentLocation == null) return;

    if (selectionBoundary != null) {
      if (!isValidBoundary(selectionBoundary!)) {
        cubit.emit(
          cubit.state.copyWith(
            hintText: 'The allowed area is not configured correctly.',
            canSetLocation: false,
            loadingPlaceName: false,
          ),
        );
        return;
      }

      if (!isWithinBoundary(currentLocation, selectionBoundary!)) {
        cubit.emit(
          cubit.state.copyWith(
            hintText: selectionBoundary!.outsideAreaMessage,
            canSetLocation: false,
            loadingPlaceName: false,
          ),
        );
        return;
      }
    }

    if (restoreSearchedLocationIfCameraMatches(currentLocation)) return;

    if (cubit.zoom == null || cubit.zoom! < minimumSelectionZoom) {
      cubit.emit(
        cubit.state.copyWith(
          hintText: 'Zoom in to choose a precise location.',
          canSetLocation: false,
          loadingPlaceName: false,
        ),
      );
      return;
    }

    reverseGeocodingCancelToken?.cancel('A newer address lookup replaced it.');
    reverseGeocodingCancelToken = CancelToken();
    await getPlaceName();
  }

  bool restoreSearchedLocationIfCameraMatches(LatLng currentLocation) {
    final LocationLatLngAndDisplayNameEntity? searchedLocation =
        pendingSearchedLocation;
    if (searchedLocation == null ||
        !isSameLocation(
          currentLocation,
          LocationCoordinatesEntity(
            latitude: searchedLocation.lat.toDouble(),
            longitude: searchedLocation.lon.toDouble(),
          ),
        )) {
      return false;
    }

    pendingSearchedLocation = null;
    cubit.emit(
      cubit.state.copyWith(
        hintText: searchedLocation.displayName,
        canSetLocation: true,
        loadingPlaceName: false,
      ),
    );
    return true;
  }

  bool isValidBoundary(MapSelectionBoundaryEntity boundary) {
    if (boundary.points.length < 3) return false;

    final Set<LocationCoordinatesEntity> distinctPoints = boundary.points
        .toSet();
    if (distinctPoints.length < 3) return false;

    for (final LocationCoordinatesEntity point in boundary.points) {
      if (!point.latitude.isFinite ||
          !point.longitude.isFinite ||
          point.latitude < -90 ||
          point.latitude > 90 ||
          point.longitude < -180 ||
          point.longitude > 180) {
        return false;
      }
    }

    return true;
  }

  bool isWithinBoundary(LatLng point, MapSelectionBoundaryEntity boundary) {
    bool isInside = false;
    final List<LocationCoordinatesEntity> points = boundary.points;
    int previousIndex = points.length - 1;

    for (int currentIndex = 0; currentIndex < points.length; currentIndex++) {
      final LocationCoordinatesEntity currentPoint = points[currentIndex];
      final LocationCoordinatesEntity previousPoint = points[previousIndex];
      final double currentLongitude = normalizeLongitude(
        currentPoint.longitude,
        point.longitude,
      );
      final double previousLongitude = normalizeLongitude(
        previousPoint.longitude,
        point.longitude,
      );

      if (isOnBoundaryEdge(
        point.latitude,
        point.longitude,
        previousPoint.latitude,
        previousLongitude,
        currentPoint.latitude,
        currentLongitude,
      )) {
        return true;
      }

      final bool crossesLatitude =
          (currentPoint.latitude > point.latitude) !=
          (previousPoint.latitude > point.latitude);
      if (crossesLatitude) {
        final double crossingLongitude =
            (previousLongitude - currentLongitude) *
                (point.latitude - currentPoint.latitude) /
                (previousPoint.latitude - currentPoint.latitude) +
            currentLongitude;
        if (point.longitude < crossingLongitude) isInside = !isInside;
      }

      previousIndex = currentIndex;
    }

    return isInside;
  }

  double normalizeLongitude(double longitude, double referenceLongitude) {
    double normalizedLongitude = longitude;
    while (normalizedLongitude - referenceLongitude > 180) {
      normalizedLongitude -= 360;
    }
    while (normalizedLongitude - referenceLongitude < -180) {
      normalizedLongitude += 360;
    }
    return normalizedLongitude;
  }

  bool isOnBoundaryEdge(
    double pointLatitude,
    double pointLongitude,
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    const double tolerance = 0.00000001;
    final double crossProduct =
        (pointLongitude - startLongitude) * (endLatitude - startLatitude) -
        (pointLatitude - startLatitude) * (endLongitude - startLongitude);
    if (crossProduct.abs() > tolerance) return false;

    return pointLongitude >=
            math.min(startLongitude, endLongitude) - tolerance &&
        pointLongitude <= math.max(startLongitude, endLongitude) + tolerance &&
        pointLatitude >= math.min(startLatitude, endLatitude) - tolerance &&
        pointLatitude <= math.max(startLatitude, endLatitude) + tolerance;
  }

  bool isSameLocation(
    LatLng currentLocation,
    LocationCoordinatesEntity selectedLocation,
  ) {
    const double tolerance = 0.0001;
    return (currentLocation.latitude - selectedLocation.latitude).abs() <
            tolerance &&
        (currentLocation.longitude - selectedLocation.longitude).abs() <
            tolerance;
  }

  Future<void> getCurrentLocation() async {
    if (cubit.isClosed) return;

    final int requestId = ++currentLocationRequestId;
    final Either<Failure, LocationCoordinatesEntity> result =
        await getUserCurrentPositionUseCase.call();

    if (cubit.isClosed || requestId != currentLocationRequestId) return;

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected a current location failure'),
      );
      if (failure is CancelledRequestFailure) return;
      if (failure is LocationServiceDisabledFailure) {
        cubit.emit(ShowEnableLocationDialog(previousState: cubit.state));
      } else if (failure is LocationPermissionFailure ||
          failure is LocationPermissionPermanentlyDeniedFailure) {
        cubit.emit(
          ShowPermissionDeniedDialog(
            previousState: cubit.state,
            permanentlyDenied:
                failure is LocationPermissionPermanentlyDeniedFailure,
          ),
        );
      } else {
        showToast(text: failure.message, state: ToastStates.error);
      }
      return;
    }

    final LocationCoordinatesEntity position = result.getOrElse(
      () => throw StateError('Expected a current location'),
    );
    if (cubit.isClosed || requestId != currentLocationRequestId) return;

    final LatLng currentLocation = LatLng(
      position.latitude,
      position.longitude,
    );
    cubit.currentLocation = currentLocation;
    cubit.emit(
      cubit.state.copyWith(
        hintText: 'Finding your address…',
        canSetLocation: false,
        loadingPlaceName: false,
      ),
    );
    cubit.mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(currentLocation, 16),
    );
  }

  void toggleMapType() {
    if (cubit.isClosed) return;

    cubit.emit(
      cubit.state.copyWith(
        mapType: cubit.state.mapType == MapType.normal
            ? MapType.hybrid
            : MapType.normal,
      ),
    );
  }

  void setMapType(MapType mapType) {
    if (cubit.isClosed || cubit.state.mapType == mapType) return;
    cubit.emit(cubit.state.copyWith(mapType: mapType));
  }

  Future<void> getPlaceName() async {
    if (cubit.isClosed) return;

    final LatLng? currentLocation = cubit.currentLocation;
    if (currentLocation == null ||
        reverseGeocodingCancelToken == null ||
        reverseGeocodingCancelToken!.isCancelled) {
      return;
    }

    final int requestId = ++reverseGeocodingRequestId;
    cubit.emit(cubit.state.copyWith(loadingPlaceName: true));

    try {
      final Either<Failure, String> result = await getPlaceNameUseCase.call(
        currentLocation: LocationCoordinatesEntity(
          latitude: currentLocation.latitude,
          longitude: currentLocation.longitude,
        ),
        cancelToken: reverseGeocodingCancelToken!,
      );

      if (cubit.isClosed ||
          requestId != reverseGeocodingRequestId ||
          reverseGeocodingCancelToken == null ||
          reverseGeocodingCancelToken!.isCancelled ||
          currentLocation != cubit.currentLocation) {
        return;
      }

      if (result.isLeft()) {
        final Failure failure = result.swap().getOrElse(
          () => throw StateError('Expected an address lookup failure'),
        );
        if (failure is! CancelledRequestFailure) {
          cubit.emit(
            cubit.state.copyWith(
              hintText: failure.message,
              canSetLocation: false,
              loadingPlaceName: false,
            ),
          );
        }
        return;
      }

      final String placeName = result
          .getOrElse(() => throw StateError('Expected an address'))
          .trim();
      if (placeName.isEmpty) {
        cubit.emit(
          cubit.state.copyWith(
            hintText: 'Could not detect this address.',
            canSetLocation: false,
            loadingPlaceName: false,
          ),
        );
        return;
      }

      cubit.emit(
        cubit.state.copyWith(
          hintText: placeName,
          canSetLocation: true,
          loadingPlaceName: false,
        ),
      );
    } finally {
      if (requestId == reverseGeocodingRequestId &&
          reverseGeocodingCancelToken != null) {
        reverseGeocodingCancelToken!.cancel();
        reverseGeocodingCancelToken = null;
      }
    }
  }

  void selectSearchedLocation(
    LocationLatLngAndDisplayNameEntity searchedLocation,
  ) {
    if (cubit.isClosed) return;

    final LatLng selectedPosition = LatLng(
      searchedLocation.lat.toDouble(),
      searchedLocation.lon.toDouble(),
    );
    if (selectionBoundary != null &&
        (!isValidBoundary(selectionBoundary!) ||
            !isWithinBoundary(selectedPosition, selectionBoundary!))) {
      pendingSearchedLocation = null;
      cubit.currentLocation = selectedPosition;
      cubit.emit(
        cubit.state.copyWith(
          hintText: isValidBoundary(selectionBoundary!)
              ? selectionBoundary!.outsideAreaMessage
              : 'The allowed area is not configured correctly.',
          canSetLocation: false,
          loadingPlaceName: false,
        ),
      );
      return;
    }

    reverseGeocodingCancelToken?.cancel(
      'Search result selected instead of the current address lookup.',
    );
    reverseGeocodingCancelToken = null;
    pendingSearchedLocation = searchedLocation;
    cubit.currentLocation = selectedPosition;
    cubit.zoom = 17;
    cubit.emit(
      cubit.state.copyWith(
        hintText: searchedLocation.displayName,
        canSetLocation: true,
        loadingPlaceName: false,
      ),
    );
  }

  Future<void> setLocation({
    required LocationLatLngAndDisplayNameEntity
    locationLatLngAndDisplayNameEntity,
  }) async {
    final LatLng? currentLocation = cubit.currentLocation;
    if (cubit.isClosed ||
        !cubit.state.canSetLocation ||
        currentLocation == null ||
        currentLocation.latitude !=
            locationLatLngAndDisplayNameEntity.lat.toDouble() ||
        currentLocation.longitude !=
            locationLatLngAndDisplayNameEntity.lon.toDouble() ||
        cubit.state.hintText !=
            locationLatLngAndDisplayNameEntity.displayName) {
      return;
    }

    if (selectionBoundary != null &&
        (!isValidBoundary(selectionBoundary!) ||
            !isWithinBoundary(currentLocation, selectionBoundary!))) {
      cubit.emit(
        cubit.state.copyWith(
          hintText: isValidBoundary(selectionBoundary!)
              ? selectionBoundary!.outsideAreaMessage
              : 'The allowed area is not configured correctly.',
          canSetLocation: false,
          loadingPlaceName: false,
        ),
      );
      return;
    }

    if (dontUpdateRemotely) {
      emitSelectedLocation(locationLatLngAndDisplayNameEntity);
      return;
    }

    final String? userId = AppConstants.user?.id;
    if (userId == null || userId.isEmpty) {
      showToast(
        text: 'Sign in is required to save this location.',
        state: ToastStates.error,
      );
      return;
    }
    if (cubit.state.isSettingLocation) return;

    updateLocationCancelToken?.cancel('Location update replaced.');
    updateLocationCancelToken = CancelToken();
    final int requestId = ++updateLocationRequestId;
    cubit.emit(cubit.state.copyWith(isSettingLocation: true));

    try {
      final Either<Failure, Unit> result = await updateUserLocationUseCase.call(
        locationLatLngAndDisplayNameEntity: locationLatLngAndDisplayNameEntity,
        userId: userId,
        cancelToken: updateLocationCancelToken!,
      );

      if (cubit.isClosed ||
          requestId != updateLocationRequestId ||
          updateLocationCancelToken == null ||
          updateLocationCancelToken!.isCancelled) {
        return;
      }

      if (AppConstants.user?.id != userId) {
        cubit.emit(cubit.state.copyWith(isSettingLocation: false));
        showToast(
          text: 'The signed-in account changed before the location was saved.',
          state: ToastStates.error,
        );
        return;
      }

      if (result.isLeft()) {
        final Failure failure = result.swap().getOrElse(
          () => throw StateError('Expected a location update failure'),
        );
        showToast(text: failure.message, state: ToastStates.error);
        cubit.emit(cubit.state.copyWith(isSettingLocation: false));
        return;
      }

      AppConstants.user = AppConstants.user?.copyWith(
        writtenLocation: locationLatLngAndDisplayNameEntity.displayName,
        lat: locationLatLngAndDisplayNameEntity.lat.toDouble(),
        lng: locationLatLngAndDisplayNameEntity.lon.toDouble(),
      );
      emitSelectedLocation(locationLatLngAndDisplayNameEntity);
    } finally {
      if (requestId == updateLocationRequestId) {
        updateLocationCancelToken?.cancel();
        updateLocationCancelToken = null;
      }
    }
  }

  void emitSelectedLocation(LocationLatLngAndDisplayNameEntity location) {
    cubit.emit(
      SetUserLocation(
        previousState: cubit.state,
        userLocation: LatLng(location.lat.toDouble(), location.lon.toDouble()),
        userTextLocation: location.displayName,
      ),
    );
  }

  void dispose() {
    currentLocationRequestId++;
    reverseGeocodingRequestId++;
    updateLocationRequestId++;
    reverseGeocodingCancelToken?.cancel('Map feature disposed.');
    updateLocationCancelToken?.cancel('Map feature disposed.');
    reverseGeocodingCancelToken = null;
    updateLocationCancelToken = null;
  }
}
