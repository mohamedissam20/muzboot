import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/map_selection_boundary_entity.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/use_cases/get_place_name_use_case.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/use_cases/get_user_current_position_use_case.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/use_cases/set_user_location_use_case.dart';

import 'handlers/google_maps_handler.dart';
import 'google_maps_states.dart';

class GoogleMapsCubit extends Cubit<GoogleMapsStates> {
  final GetPlaceNameUseCase getPlaceNameUseCase;
  final GetUserCurrentPositionUseCase getUserCurrentPositionUseCase;
  final UpdateUserLocationUseCase updateUserLocationUseCase;
  final bool dontUpdateRemotely;
  final MapSelectionBoundaryEntity? selectionBoundary;

  late final GoogleMapsHandler googleMapsHandler;

  GoogleMapsCubit({
    required this.getPlaceNameUseCase,
    required this.getUserCurrentPositionUseCase,
    required this.updateUserLocationUseCase,
    required this.dontUpdateRemotely,
    this.selectionBoundary,
  }) : super(GoogleMapsStates.initial()) {
    googleMapsHandler = GoogleMapsHandler(
      this,
      getPlaceNameUseCase: getPlaceNameUseCase,
      getUserCurrentPositionUseCase: getUserCurrentPositionUseCase,
      updateUserLocationUseCase: updateUserLocationUseCase,
      dontUpdateRemotely: dontUpdateRemotely,
      selectionBoundary: selectionBoundary,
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

  LatLng? currentLocation;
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

  void setMapType(MapType mapType) => googleMapsHandler.setMapType(mapType);

  Future<void> getPlaceName() => googleMapsHandler.getPlaceName();

  void handleBackFromSearch(LocationLatLngAndDisplayNameEntity? selectedPlace) {
    final GoogleMapController? controller = mapController;
    if (selectedPlace == null) return;

    googleMapsHandler.selectSearchedLocation(selectedPlace);
    controller?.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(selectedPlace.lat.toDouble(), selectedPlace.lon.toDouble()),
        17,
      ),
    );
  }

  Future<void> setLocation({
    required LocationLatLngAndDisplayNameEntity
    locationLatLngAndDisplayNameEntity,
  }) => googleMapsHandler.setLocation(
    locationLatLngAndDisplayNameEntity: locationLatLngAndDisplayNameEntity,
  );
}
