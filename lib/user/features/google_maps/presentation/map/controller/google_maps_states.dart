import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class GoogleMapsStates extends Equatable {

  final bool canSetLocation;
  final String hintText;
  final MapType mapType;
  final bool loadingPlaceName;
  final bool isSettingUserLocation;

  const GoogleMapsStates({
    required this.canSetLocation,
    required this.hintText,
    required this.mapType,
    required this.loadingPlaceName,
    required this.isSettingUserLocation,
  });

  factory GoogleMapsStates.initial() {
    return GoogleMapsStates(
      canSetLocation : false,
      hintText : "Move to set your location",
      mapType : MapType.normal,
      loadingPlaceName : false,
      isSettingUserLocation: false,
    );
  }

  GoogleMapsStates copyWith({
    bool? canSetLocation,
    String? hintText,
    MapType? mapType,
    bool? loadingPlaceName,
    bool? isSettingUserLocation,
  }) {
    return GoogleMapsStates(
      canSetLocation: canSetLocation ?? this.canSetLocation,
      hintText: hintText ?? this.hintText,
      mapType: mapType ?? this.mapType,
      loadingPlaceName: loadingPlaceName ?? this.loadingPlaceName,
      isSettingUserLocation: isSettingUserLocation ?? this.isSettingUserLocation,
    );
  }

  @override
  List<Object?> get props => [
    canSetLocation,
    hintText,
    mapType,
    loadingPlaceName,
    isSettingUserLocation,
  ];
}

class ShowPermissionDeniedDialog extends GoogleMapsStates {
  final DateTime timestamp = DateTime.now();
  ShowPermissionDeniedDialog({
    required GoogleMapsStates previousState,
  }) : super(
    canSetLocation : previousState.canSetLocation,
    hintText : previousState.hintText,
    mapType : previousState.mapType,
    loadingPlaceName : false,
    isSettingUserLocation: previousState.isSettingUserLocation,
  );

  @override
  List<Object?> get props => super.props + [timestamp];
}

class ShowEnableLocationDialog extends GoogleMapsStates {
  final DateTime timestamp = DateTime.now();
  ShowEnableLocationDialog({
    required GoogleMapsStates previousState,
  }) : super(
    canSetLocation : previousState.canSetLocation,
    hintText : previousState.hintText,
    mapType : previousState.mapType,
    loadingPlaceName : false,
    isSettingUserLocation: previousState.isSettingUserLocation,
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
    canSetLocation : previousState.canSetLocation,
    hintText : previousState.hintText,
    mapType : previousState.mapType,
    loadingPlaceName : previousState.loadingPlaceName,
    isSettingUserLocation: previousState.isSettingUserLocation,
  );
}

