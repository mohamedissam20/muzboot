import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/user/features/google_maps/domain/use_cases/get_place_name_use_case.dart';
import 'package:shopping/user/features/google_maps/domain/use_cases/get_user_current_position_use_case.dart';
import 'package:shopping/user/features/google_maps/domain/use_cases/set_user_location_use_case.dart';

import 'handlers/google_maps_handler.dart';
import 'google_maps_states.dart';

class GoogleMapsCubit extends Cubit<GoogleMapsStates> {
  final GetPlaceNameUseCase getPlaceNameUseCase;
  final GetUserCurrentPositionUseCase getUserCurrentPositionUseCase;
  final UpdateUserLocationUseCase updateUserLocationUseCase;
  final bool selectionOnly;

  late final GoogleMapsHandler googleMapsHandler;

  GoogleMapsCubit({
    required this.getPlaceNameUseCase,
    required this.getUserCurrentPositionUseCase,
    required this.updateUserLocationUseCase,
    required this.selectionOnly,
  }) : super(GoogleMapsStates.initial()) {
    googleMapsHandler = GoogleMapsHandler(
      this,
      getPlaceNameUseCase: getPlaceNameUseCase,
      getUserCurrentPositionUseCase: getUserCurrentPositionUseCase,
      updateUserLocationUseCase: updateUserLocationUseCase,
      selectionOnly: selectionOnly,
    );
  }

  @override
  void emit(GoogleMapsStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    googleMapsHandler.dispose();
    await super.close();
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

  void onCameraMove(CameraPosition position) =>
      googleMapsHandler.onCameraMove(position);

  Future<void> onCameraIdle({LatLng? initialLocation}) =>
      googleMapsHandler.onCameraIdle(initialLocation: initialLocation);

  Future<void> getCurrentLocation() => googleMapsHandler.getCurrentLocation();

  void toggleMapType() => googleMapsHandler.toggleMapType();

  Future<void> getPlaceName() => googleMapsHandler.getPlaceName();

  void handleBackFromSearch(LatLng? selectedPlacePosition) {
    final GoogleMapController? controller = mapController;
    if (controller == null || selectedPlacePosition == null) return;

    controller.animateCamera(
      CameraUpdate.newLatLngZoom(selectedPlacePosition, 18),
    );
  }

  Future<void> setLocation({
    required LocationLatLngAndDisplayNameEntity
    locationLatLngAndDisplayNameEntity,
  }) => googleMapsHandler.setLocation(
    locationLatLngAndDisplayNameEntity: locationLatLngAndDisplayNameEntity,
  );
}
