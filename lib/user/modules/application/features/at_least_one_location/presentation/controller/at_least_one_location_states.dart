import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/modules/application/core/entities_and_models/location/location_entity.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';

class AtLeastOneLocationStates extends Equatable {
  final bool isLoading;
  final LocationLatLngAndDisplayNameEntity? selectedLocation;
  final bool isLocationNameValid;
  final String? errorMessage;

  const AtLeastOneLocationStates({
    required this.isLoading,
    this.selectedLocation,
    this.isLocationNameValid = true,
    this.errorMessage,
  });

  factory AtLeastOneLocationStates.initial() {
    return const AtLeastOneLocationStates(isLoading: false);
  }

  AtLeastOneLocationStates copyWith({
    bool? isLoading,
    LocationLatLngAndDisplayNameEntity? selectedLocation,
    bool clearSelectedLocation = false,
    bool? isLocationNameValid,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AtLeastOneLocationStates(
      isLoading: isLoading ?? this.isLoading,
      selectedLocation: clearSelectedLocation
          ? null
          : selectedLocation ?? this.selectedLocation,
      isLocationNameValid: isLocationNameValid ?? this.isLocationNameValid,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    selectedLocation,
    isLocationNameValid,
    errorMessage,
  ];
}

class AtLeastOneLocationCompleted extends AtLeastOneLocationStates {
  final AuthenticationUserEntity authenticationUserEntity;
  final LocationEntity? savedLocationEntity;

  const AtLeastOneLocationCompleted({
    required this.authenticationUserEntity,
    required this.savedLocationEntity,
    required super.selectedLocation,
    required super.isLocationNameValid,
  }) : super(isLoading: false);

  @override
  List<Object?> get props => [
    ...super.props,
    authenticationUserEntity,
    savedLocationEntity,
  ];
}
