import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class GoogleMapsStates extends Equatable {
  final bool canSetLocation;
  final String hintText;
  final MapType mapType;
  final bool loadingPlaceName;
  final bool isSettingLocation;

  const GoogleMapsStates({
    required this.canSetLocation,
    required this.hintText,
    required this.mapType,
    required this.loadingPlaceName,
    required this.isSettingLocation,
  });

  factory GoogleMapsStates.initial() {
    return GoogleMapsStates(
      canSetLocation: false,
      hintText: 'Search for a place or move the map to choose a location.',
      mapType: MapType.normal,
      loadingPlaceName: false,
      isSettingLocation: false,
    );
  }

  GoogleMapsStates copyWith({
    bool? canSetLocation,
    String? hintText,
    MapType? mapType,
    bool? loadingPlaceName,
    bool? isSettingLocation,
  }) {
    return GoogleMapsStates(
      canSetLocation: canSetLocation ?? this.canSetLocation,
      hintText: hintText ?? this.hintText,
      mapType: mapType ?? this.mapType,
      loadingPlaceName: loadingPlaceName ?? this.loadingPlaceName,
      isSettingLocation: isSettingLocation ?? this.isSettingLocation,
    );
  }

  @override
  List<Object?> get props => [
    canSetLocation,
    hintText,
    mapType,
    loadingPlaceName,
    isSettingLocation,
  ];
}

class ShowPermissionDeniedDialog extends GoogleMapsStates {
  final DateTime timestamp = DateTime.now();
  final bool permanentlyDenied;

  ShowPermissionDeniedDialog({
    required GoogleMapsStates previousState,
    required this.permanentlyDenied,
  }) : super(
         canSetLocation: previousState.canSetLocation,
         hintText: previousState.hintText,
         mapType: previousState.mapType,
         loadingPlaceName: false,
         isSettingLocation: previousState.isSettingLocation,
       );

  @override
  List<Object?> get props => super.props + [timestamp, permanentlyDenied];
}

class ShowEnableLocationDialog extends GoogleMapsStates {
  final DateTime timestamp = DateTime.now();
  ShowEnableLocationDialog({required GoogleMapsStates previousState})
    : super(
        canSetLocation: previousState.canSetLocation,
        hintText: previousState.hintText,
        mapType: previousState.mapType,
        loadingPlaceName: false,
        isSettingLocation: previousState.isSettingLocation,
      );

  @override
  List<Object?> get props => super.props + [timestamp];
}

class SetUserLocation extends GoogleMapsStates {
  final LatLng userLocation;
  final String userTextLocation;
  SetUserLocation({
    required GoogleMapsStates previousState,
    required this.userLocation,
    required this.userTextLocation,
  }) : super(
         canSetLocation: previousState.canSetLocation,
         hintText: previousState.hintText,
         mapType: previousState.mapType,
         loadingPlaceName: previousState.loadingPlaceName,
         isSettingLocation: false,
       );

  @override
  List<Object?> get props => super.props + [userLocation, userTextLocation];
}
