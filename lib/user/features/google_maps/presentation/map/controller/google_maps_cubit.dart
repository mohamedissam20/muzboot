import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/location_failures/location_failures.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/failures/permission_failures/permission_failures.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/user/features/google_maps/domain/use_cases/set_user_location_use_case.dart';
import 'dart:math' as math;
import '../../../domain/use_cases/get_place_name_use_case.dart';
import '../../../domain/use_cases/get_user_current_position_use_case.dart';
import 'google_maps_states.dart';

class GoogleMapsCubit extends Cubit<GoogleMapsStates> {
  final GetPlaceNameUseCase getPlaceNameUseCase;
  final GetUserCurrentPositionUseCase getUserCurrentPositionUseCase;
  final UpdateUserLocationUseCase updateUserLocationUseCase;

  GoogleMapsCubit({
    required this.getPlaceNameUseCase,
    required this.getUserCurrentPositionUseCase,
    required this.updateUserLocationUseCase,
  }) : super(GoogleMapsStates.initial());

  CancelToken? updateLocationCancelToken;

  @override
  void emit(GoogleMapsStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    currentCancelMoveToken?.cancel();
    updateLocationCancelToken?.cancel();
    return super.close();
  }

  double? zoom;

  final List<LatLng> fayoum = [
    LatLng(29.329483586008674, 30.843508020043373),
    LatLng(29.325153953361852, 30.832521021366116),
    LatLng(29.32064172635622, 30.82872334867716),
    LatLng(29.31292990464223, 30.827351734042168),
    LatLng(29.306343699513185, 30.82560393959284),
    LatLng(29.30100262062721, 30.82998163998127),
    LatLng(29.294999567041582, 30.83655539900064),
    LatLng(29.293703357033287, 30.857072286307808),
    LatLng(29.307801132819165, 30.871132425963875),
    LatLng(29.322845832118585, 30.86992274969816),
    LatLng(29.331068714077865, 30.86057759821415),
    LatLng(29.331583151968537, 30.85120160132647),
  ];

  LatLng? currentLocation;
  CancelToken? currentCancelMoveToken;
  GoogleMapController? mapController;

  CameraPosition? initialCameraPosition;

  void onMapCreated(GoogleMapController controller) =>
      mapController = controller;

  void onCameraMove(CameraPosition position) {
    currentCancelMoveToken?.cancel("Request canceled due to a new call.");
    zoom = position.zoom;
    currentLocation = position.target;
    emit(
      state.copyWith(
        loadingPlaceName: false,
        canSetLocation: false,
        hintText: "moving...",
      ),
    );
  }

  bool isInPolygon(LatLng point, List<LatLng> polygon) {
    int intersections = 0;
    for (int i = 0; i < polygon.length; i++) {
      LatLng vertex1 = polygon[i];
      LatLng vertex2 = polygon[(i + 1) % polygon.length];
      if (isIntersecting(point, vertex1, vertex2)) intersections++;
    }
    return (intersections % 2) == 1;
  }

  bool isIntersecting(LatLng point, LatLng vertex1, LatLng vertex2) {
    if ((point.latitude > math.min(vertex1.latitude, vertex2.latitude)) &&
        (point.latitude <= math.max(vertex1.latitude, vertex2.latitude)) &&
        (point.longitude <= math.max(vertex1.longitude, vertex2.longitude))) {
      double slope =
          (vertex2.longitude - vertex1.longitude) /
          (vertex2.latitude - vertex1.latitude);
      double intersectionLongitude =
          vertex1.longitude + (point.latitude - vertex1.latitude) * slope;
      return point.longitude <= intersectionLongitude;
    }
    return false;
  }

  Future<void> onCameraIdle({LatLng? initialLocation}) async {
    if (currentLocation == null) {
      if (initialLocation != null) {
        initialCameraPosition = CameraPosition(
          target: initialLocation,
          zoom: 18.0,
        );
      } else {
        initialCameraPosition = CameraPosition(
          target: const LatLng(29.3152704076674, 30.852594673633572),
          zoom: 18.0,
        );
      }
      onCameraMove(initialCameraPosition!);
    }

    if (zoom! < 18) {
      emit(
        state.copyWith(
          hintText: 'zoom in to detect your location',
          canSetLocation: false,
          loadingPlaceName: false,
        ),
      );
    } else {
      if (isInPolygon(currentLocation!, fayoum)) {
        currentCancelMoveToken = CancelToken();
        getPlaceName();
      } else {
        emit(
          state.copyWith(
            hintText: "out of our range",
            canSetLocation: false,
            loadingPlaceName: false,
          ),
        );
      }
    }
  }

  Future<void> getCurrentLocation() async {
    final Either<Failure, Position> result = await getUserCurrentPositionUseCase
        .call();

    return result.fold(
      (Failure failure) {
        if (failure is! CancelledRequestFailure) {
          if (failure is LocationServiceDisabledFailure) {
            return emit(ShowEnableLocationDialog(previousState: state));
          } else if (failure is LocationPermissionFailure) {
            return emit(ShowPermissionDeniedDialog(previousState: state));
          } else {
            showToast(text: failure.message, state: ToastStates.error);
          }
        }
      },
      (Position position) {
        currentLocation = LatLng(position.latitude, position.longitude);
        if (mapController != null) {
          mapController!.animateCamera(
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
    emit(
      state.copyWith(
        mapType: state.mapType == MapType.normal
            ? MapType.hybrid
            : MapType.normal,
      ),
    );
  }

  Future<void> getPlaceName() async {
    emit(state.copyWith(loadingPlaceName: true));

    final Either<Failure, String> result = await getPlaceNameUseCase.call(
      latLng: currentLocation!,
      currentCancelMoveToken: currentCancelMoveToken!,
    );

    return result.fold(
      (Failure failure) {
        if (failure is! CancelledRequestFailure) {
          return emit(
            state.copyWith(
              hintText: failure.message,
              canSetLocation: false,
              loadingPlaceName: false,
            ),
          );
        }
      },
      (String placeName) {
        emit(
          state.copyWith(
            hintText: placeName,
            canSetLocation: true,
            loadingPlaceName: false,
          ),
        );
      },
    );
  }

  void handleBackFromSearch(selectedPlacePosition) => mapController!
      .animateCamera(CameraUpdate.newLatLngZoom(selectedPlacePosition, 18));

  Future<void> setLocation({
    required LocationLatLngAndDisplayNameEntity
    locationLatLngAndDisplayNameEntity,
  }) async {
    final bool isCreateAccount = AppConstants.user == null;

    if (isCreateAccount) {
      emit(
        SetUserLocation(
          previousState: state,
          userLocation: LatLng(
            locationLatLngAndDisplayNameEntity.lat as double,
            locationLatLngAndDisplayNameEntity.lon as double,
          ),
          userTextLocation: locationLatLngAndDisplayNameEntity.displayName,
        ),
      );
    } else {
      emit(state.copyWith(isSettingLocation: true));

      updateLocationCancelToken?.cancel();
      updateLocationCancelToken = CancelToken();

      final Either<Failure, Unit> settingUserLocationResult =
          await updateUserLocationUseCase.call(
            locationLatLngAndDisplayNameEntity:
                locationLatLngAndDisplayNameEntity,
            userId: AppConstants.user!.id!,
            cancelToken: updateLocationCancelToken!,
          );

      return settingUserLocationResult.fold(
        (Failure failure) {
          showToast(text: failure.message, state: ToastStates.error);
          return emit(state.copyWith(isSettingLocation: false));
        },
        (_) {
          AppConstants.user = AppConstants.user?.copyWith(
            writtenLocation: locationLatLngAndDisplayNameEntity.displayName,
            lat: locationLatLngAndDisplayNameEntity.lat as double,
            lng: locationLatLngAndDisplayNameEntity.lon as double,
          );
          return emit(
            SetUserLocation(
              previousState: state,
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
  }
}
