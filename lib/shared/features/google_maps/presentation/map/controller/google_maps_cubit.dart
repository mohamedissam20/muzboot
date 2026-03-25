import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shopping/user/core/constants.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/toast.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_entity.dart';
import 'package:shopping/shared/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/shared/features/google_maps/domain/use_cases/get_user_current_position_use_case.dart';
import 'dart:math' as math;
import 'package:permission_handler/permission_handler.dart' as app_settings;
import 'package:shopping/shared/features/google_maps/domain/use_cases/set_user_location_use_case.dart';
import '../../../../../app_constants.dart';
import '../../../../../failures/dio_failures.dart';
import '../../../../../failures/permission_failures.dart';
import '../../../domain/use_cases/get_place_name_use_case.dart';
import '../screen/map_screen.dart';
import 'google_maps_states.dart';

class GoogleMapsCubit extends Cubit<GoogleMapsStates> {
  final GetPlaceNameUseCase getPlaceNameUseCase;
  final GetUserCurrentPositionUseCase getUserCurrentPositionUseCase;
  final SetUserLocationUseCase setUserLocationUseCase;

  GoogleMapsCubit({
    required this.getPlaceNameUseCase,
    required this.getUserCurrentPositionUseCase,
    required this.setUserLocationUseCase,
  }) : super(GoogleMapsStates.initial());

  CancelToken? setUserLocationCancelToken;

  @override
  void emit(GoogleMapsStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    currentCancelMoveToken?.cancel();
    setUserLocationCancelToken?.cancel();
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

      zoom = initialCameraPosition!.zoom;
      currentLocation = initialCameraPosition!.target;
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
        if (failure is! CancelTokenFailure) {
          if (failure is LocationDisabledFailure) {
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
        if (failure is! CancelTokenFailure) {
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

  // Future<void> setUserLocation({
  //   required String userLocationName,
  //   required LatLng userLocation,
  // })async {
  //
  //   emit(state.copyWith(loadingToSetLocation: true,),);
  //
  //   try{
  //     if(user != null)
  //     {
  //       await setUserLocation(userLocationName: userLocationName, userLocation: userLocation);
  //       user!.userLat = userLocation.latitude;
  //       user!.userLng = userLocation.longitude;
  //       user!.userWrittenLocation = userLocationName;
  //       emit(SetUserLocation(previousState: state));
  //     }
  //     else
  //     {
  //       userLocation = LatLng(userLocation.latitude, userLocation.longitude);
  //       userLocationName = userLocationName;
  //       emit(SetUserLocation(previousState: state));
  //     }
  //   }
  //   on TimeoutException
  //   {
  //     showToast(text: ToastTexts.weakInternetConnection, state: ToastStates.error);
  //     emit(state.copyWith(loadingToSetLocation: false,),);
  //   }
  //   on FirebaseException catch (e)
  //   {
  //     if(e.code == "unavailable")
  //     {
  //       showToast(text: ToastTexts.noInternetConnection, state: ToastStates.error);
  //     }
  //     else
  //     {
  //       showToast(text: ToastTexts.serverError, state: ToastStates.error);
  //     }
  //
  //     emit(state.copyWith(loadingToSetLocation: false,),);
  //
  //   }
  //   catch (e)
  //   {
  //     if(e is !StateError)
  //     {
  //       showToast(text: ToastTexts.somethingWentError, state: ToastStates.error);
  //       emit(state.copyWith(loadingToSetLocation: false,),);
  //     }
  //   }
  // }

  void showLocationDialog({
    required BuildContext context,
    required bool isPermissionDialog,
  }) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          isPermissionDialog
              ? "Permission Required"
              : "Location Services Disabled",
        ),
        content: Text(
          isPermissionDialog
              ? "Location permissions are permanently denied. Please enable them from the app settings."
              : "Please enable location services in Settings.",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              app_settings.openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  Future<void> setUserLocation({
    required bool isCreateAccount,
    GoogleMapScreenModel? googleMapScreenModel,
  }) async {
    if (isCreateAccount) {
      emit(
        SetUserLocation(
          previousState: state,
          userLocation: currentLocation!,
          userTextLocation: state.hintText,
        ),
      );
    } else {
      if (googleMapScreenModel != null) {
        emit(state.copyWith(isSettingUserLocation: true));

        setUserLocationCancelToken?.cancel();
        setUserLocationCancelToken = CancelToken();

        final Either<Failure, Unit> settingUserLocationResult =
            await setUserLocationUseCase.call(
              accessToken: AppConstants.accessToken!,
              locationEntity: LocationEntity(
                lat: currentLocation!.latitude,
                lon: currentLocation!.longitude,
                displayName: state.hintText,
              ),
              userId: Constants.user!.id!,
              cancelToken: setUserLocationCancelToken!,
            );

        settingUserLocationResult.fold(
          (Failure failure) {
            showToast(text: failure.message, state: ToastStates.error);
            emit(state.copyWith(isSettingUserLocation: false));
          },
          (_) {
            Constants.user = UserEntity(
              firstname: Constants.user!.firstname,
              lastname: Constants.user!.lastname,
              phone: Constants.user!.phone,
              email: Constants.user!.email,
              lat: currentLocation!.latitude,
              lng: currentLocation!.longitude,
              id: Constants.user!.id,
              writtenLocation: state.hintText,
              image: Constants.user!.image,
              pin: Constants.user!.pin,
              countryKey: Constants.user!.countryKey,
              countryCode: Constants.user!.countryCode,
            );

            emit(
              SetUserLocation(
                previousState: state,
                userLocation: currentLocation!,
                userTextLocation: state.hintText,
              ),
            );
          },
        );
      }
    }
  }
}
