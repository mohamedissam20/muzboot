import 'dart:math' as math;

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/location_failures/location_failures.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/failures/permission_failures/permission_failures.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/user/features/google_maps/domain/use_cases/get_place_name_use_case.dart';
import 'package:shopping/user/features/google_maps/domain/use_cases/get_user_current_position_use_case.dart';
import 'package:shopping/user/features/google_maps/domain/use_cases/set_user_location_use_case.dart';

import '../google_maps_cubit.dart';
import '../google_maps_states.dart';

class GoogleMapsHandler {
  final GoogleMapsCubit _cubit;
  final GetPlaceNameUseCase getPlaceNameUseCase;
  final GetUserCurrentPositionUseCase getUserCurrentPositionUseCase;
  final UpdateUserLocationUseCase updateUserLocationUseCase;

  GoogleMapsHandler(
    this._cubit, {
    required this.getPlaceNameUseCase,
    required this.getUserCurrentPositionUseCase,
    required this.updateUserLocationUseCase,
  });

  CancelToken? updateLocationCancelToken;

  void onCameraMove(CameraPosition position) {
    if (_cubit.isClosed) return;

    _cubit.currentCancelMoveToken?.cancel('Request canceled due to a new call.');
    _cubit.zoom = position.zoom;
    _cubit.currentLocation = position.target;
    _cubit.emit(
      _cubit.state.copyWith(
        loadingPlaceName: false,
        canSetLocation: false,
        hintText: 'moving...',
      ),
    );
  }

  bool isInPolygon(LatLng point, List<LatLng> polygon) {
    int intersections = 0;
    for (int i = 0; i < polygon.length; i++) {
      final LatLng vertex1 = polygon[i];
      final LatLng vertex2 = polygon[(i + 1) % polygon.length];
      if (isIntersecting(point, vertex1, vertex2)) intersections++;
    }
    return (intersections % 2) == 1;
  }

  bool isIntersecting(LatLng point, LatLng vertex1, LatLng vertex2) {
    if ((point.latitude > math.min(vertex1.latitude, vertex2.latitude)) &&
        (point.latitude <= math.max(vertex1.latitude, vertex2.latitude)) &&
        (point.longitude <= math.max(vertex1.longitude, vertex2.longitude))) {
      final double slope =
          (vertex2.longitude - vertex1.longitude) /
          (vertex2.latitude - vertex1.latitude);
      final double intersectionLongitude =
          vertex1.longitude + (point.latitude - vertex1.latitude) * slope;
      return point.longitude <= intersectionLongitude;
    }
    return false;
  }

  Future<void> onCameraIdle({LatLng? initialLocation}) async {
    if (_cubit.isClosed) return;

    if (_cubit.currentLocation == null) {
      if (initialLocation != null) {
        _cubit.initialCameraPosition = CameraPosition(
          target: initialLocation,
          zoom: 18.0,
        );
      } else {
        _cubit.initialCameraPosition = CameraPosition(
          target: const LatLng(29.3152704076674, 30.852594673633572),
          zoom: 18.0,
        );
      }
      onCameraMove(_cubit.initialCameraPosition!);
    }

    if (_cubit.zoom == null || _cubit.zoom! < 18) {
      _cubit.emit(
        _cubit.state.copyWith(
          hintText: 'zoom in to detect your location',
          canSetLocation: false,
          loadingPlaceName: false,
        ),
      );
      return;
    }

    if (isInPolygon(_cubit.currentLocation!, _cubit.fayoum)) {
      _cubit.currentCancelMoveToken = CancelToken();
      await getPlaceName();
    } else {
      _cubit.emit(
        _cubit.state.copyWith(
          hintText: 'out of our range',
          canSetLocation: false,
          loadingPlaceName: false,
        ),
      );
    }
  }

  Future<void> getCurrentLocation() async {
    if (_cubit.isClosed) return;

    final Either<Failure, Position> result = await getUserCurrentPositionUseCase.call();

    if (_cubit.isClosed) return;

    result.fold(
      (Failure failure) {
        if (failure is! CancelledRequestFailure) {
          if (failure is LocationServiceDisabledFailure) {
            _cubit.emit(ShowEnableLocationDialog(previousState: _cubit.state));
          } else if (failure is LocationPermissionFailure) {
            _cubit.emit(ShowPermissionDeniedDialog(previousState: _cubit.state));
          } else {
            showToast(text: failure.message, state: ToastStates.error);
          }
        }
      },
      (Position position) {
        if (_cubit.isClosed) return;
        _cubit.currentLocation = LatLng(position.latitude, position.longitude);
        if (_cubit.mapController != null) {
          _cubit.mapController!.animateCamera(
            CameraUpdate.newLatLngZoom(
              LatLng(position.latitude, position.longitude),
              18,
            ),
          );
        }
      },
    );
  }

  void toggleMapType() {
    if (_cubit.isClosed) return;

    _cubit.emit(
      _cubit.state.copyWith(
        mapType: _cubit.state.mapType == MapType.normal
            ? MapType.hybrid
            : MapType.normal,
      ),
    );
  }

  Future<void> getPlaceName() async {
    if (_cubit.isClosed) return;

    _cubit.emit(_cubit.state.copyWith(loadingPlaceName: true));

    final Either<Failure, String> result = await getPlaceNameUseCase.call(
      latLng: _cubit.currentLocation!,
      currentCancelMoveToken: _cubit.currentCancelMoveToken!,
    );

    if (_cubit.isClosed) return;

    result.fold(
      (Failure failure) {
        if (failure is! CancelledRequestFailure) {
          _cubit.emit(
            _cubit.state.copyWith(
              hintText: failure.message,
              canSetLocation: false,
              loadingPlaceName: false,
            ),
          );
        }
      },
      (String placeName) {
        _cubit.emit(
          _cubit.state.copyWith(
            hintText: placeName,
            canSetLocation: true,
            loadingPlaceName: false,
          ),
        );
      },
    );
  }

  Future<void> setLocation({
    required LocationLatLngAndDisplayNameEntity locationLatLngAndDisplayNameEntity,
  }) async {
    if (_cubit.isClosed) return;

    final bool isCreateAccount = AppConstants.user == null;

    if (isCreateAccount) {
      _cubit.emit(
        SetUserLocation(
          previousState: _cubit.state,
          userLocation: LatLng(
            locationLatLngAndDisplayNameEntity.lat as double,
            locationLatLngAndDisplayNameEntity.lon as double,
          ),
          userTextLocation: locationLatLngAndDisplayNameEntity.displayName,
        ),
      );
      return;
    }

    _cubit.emit(_cubit.state.copyWith(isSettingLocation: true));

    updateLocationCancelToken?.cancel();
    updateLocationCancelToken = CancelToken();

    final Either<Failure, Unit> settingUserLocationResult =
        await updateUserLocationUseCase.call(
          locationLatLngAndDisplayNameEntity: locationLatLngAndDisplayNameEntity,
          userId: AppConstants.user!.id!,
          cancelToken: updateLocationCancelToken!,
        );

    if (_cubit.isClosed) return;

    settingUserLocationResult.fold(
      (Failure failure) {
        showToast(text: failure.message, state: ToastStates.error);
        _cubit.emit(_cubit.state.copyWith(isSettingLocation: false));
      },
      (_) {
        AppConstants.user = AppConstants.user?.copyWith(
          writtenLocation: locationLatLngAndDisplayNameEntity.displayName,
          lat: locationLatLngAndDisplayNameEntity.lat as double,
          lng: locationLatLngAndDisplayNameEntity.lon as double,
        );
        _cubit.emit(
          SetUserLocation(
            previousState: _cubit.state,
            userLocation: LatLng(
              locationLatLngAndDisplayNameEntity.lat as double,
              locationLatLngAndDisplayNameEntity.lon as double,
            ),
            userTextLocation: locationLatLngAndDisplayNameEntity.displayName,
          ),
        );
      },
    );
  }

  void dispose() {
    _cubit.currentCancelMoveToken?.cancel();
    updateLocationCancelToken?.cancel();
  }
}
