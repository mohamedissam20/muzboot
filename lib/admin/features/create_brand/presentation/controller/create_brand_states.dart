import 'dart:io';

import 'package:equatable/equatable.dart';

import '../../../set_delivery_zones/controller/set_delivery_zones_states.dart';

enum VerifyingStates { notVerified, verifying, verified }

class CreateBrandStates extends Equatable {
  static const _unset = Object();

  final bool submitting;
  final File? mainImage;
  final File? coverImage;
  final String? userTextLocation;
  final bool locationSuccessColor;
  final bool deliveryTimeFromSuccessColor;
  final bool deliveryTimeToSuccessColor;
  final bool deliveryZonesSuccessColor;
  final bool mainImageSuccessColor;
  final bool coverImageSuccessColor;
  final int? deliveryTimeFrom;
  final int? deliveryTimeTo;
  final List<DeliveryZone> deliveryZones;
  final bool verifyPhoneButtonSuccessColor;
  final bool verifyEmailButtonSuccessColor;
  final VerifyingStates verifyingPhoneState;
  final VerifyingStates verifyingEmailState;

  const CreateBrandStates({
    required this.submitting,
    required this.mainImage,
    required this.coverImage,
    required this.userTextLocation,
    required this.locationSuccessColor,
    required this.deliveryTimeFromSuccessColor,
    required this.deliveryTimeToSuccessColor,
    required this.deliveryZonesSuccessColor,
    required this.mainImageSuccessColor,
    required this.coverImageSuccessColor,
    required this.deliveryTimeFrom,
    required this.deliveryTimeTo,
    required this.deliveryZones,
    required this.verifyPhoneButtonSuccessColor,
    required this.verifyEmailButtonSuccessColor,
    required this.verifyingPhoneState,
    required this.verifyingEmailState,
  });

  factory CreateBrandStates.initial() => CreateBrandStates(
    submitting: false,
    mainImage: null,
    coverImage: null,
    userTextLocation: null,
    locationSuccessColor: true,
    deliveryTimeFromSuccessColor: true,
    deliveryTimeToSuccessColor: true,
    deliveryZonesSuccessColor: true,
    mainImageSuccessColor: true,
    coverImageSuccessColor: true,
    deliveryTimeFrom: null,
    deliveryTimeTo: null,
    deliveryZones: [],
    verifyPhoneButtonSuccessColor: true,
    verifyEmailButtonSuccessColor: true,
    verifyingPhoneState: VerifyingStates.notVerified,
    verifyingEmailState: VerifyingStates.notVerified,
  );

  CreateBrandStates copyWith({
    bool? submitting,
    Object? mainImage = _unset,
    Object? coverImage = _unset,
    Object? userTextLocation = _unset,
    bool? locationSuccessColor,
    bool? deliveryTimeFromSuccessColor,
    bool? deliveryTimeToSuccessColor,
    bool? deliveryZonesSuccessColor,
    bool? mainImageSuccessColor,
    bool? coverImageSuccessColor,
    Object? deliveryTimeFrom = _unset,
    Object? deliveryTimeTo = _unset,
    List<DeliveryZone>? deliveryZones,
    bool? verifyPhoneButtonSuccessColor,
    bool? verifyEmailButtonSuccessColor,
    VerifyingStates? verifyingPhoneState,
    VerifyingStates? verifyingEmailState,
  }) {
    return CreateBrandStates(
      submitting: submitting ?? this.submitting,
      mainImage: mainImage == _unset ? this.mainImage : mainImage as File?,
      coverImage: coverImage == _unset ? this.coverImage : coverImage as File?,
      userTextLocation: userTextLocation == _unset ? this.userTextLocation : userTextLocation as String?,
      locationSuccessColor: locationSuccessColor ?? this.locationSuccessColor,
      deliveryTimeFromSuccessColor: deliveryTimeFromSuccessColor ?? this.deliveryTimeFromSuccessColor,
      deliveryTimeToSuccessColor: deliveryTimeToSuccessColor ?? this.deliveryTimeToSuccessColor,
      deliveryZonesSuccessColor: deliveryZonesSuccessColor ?? this.deliveryZonesSuccessColor,
      mainImageSuccessColor: mainImageSuccessColor ?? this.mainImageSuccessColor,
      coverImageSuccessColor: coverImageSuccessColor ?? this.coverImageSuccessColor,
      deliveryTimeFrom: deliveryTimeFrom == _unset ? this.deliveryTimeFrom : deliveryTimeFrom as int?,
      deliveryTimeTo: deliveryTimeTo == _unset ? this.deliveryTimeTo : deliveryTimeTo as int?,
      deliveryZones: deliveryZones ?? this.deliveryZones,
      verifyPhoneButtonSuccessColor: verifyPhoneButtonSuccessColor ?? this.verifyPhoneButtonSuccessColor,
      verifyEmailButtonSuccessColor: verifyEmailButtonSuccessColor ?? this.verifyEmailButtonSuccessColor,
      verifyingPhoneState: verifyingPhoneState ?? this.verifyingPhoneState,
      verifyingEmailState: verifyingEmailState ?? this.verifyingEmailState,
    );
  }

  @override
  List<Object?> get props => [submitting, mainImage, coverImage, userTextLocation, locationSuccessColor, deliveryTimeFromSuccessColor, deliveryTimeToSuccessColor, deliveryZonesSuccessColor, mainImageSuccessColor, coverImageSuccessColor, deliveryTimeFrom, deliveryTimeTo, deliveryZones, verifyPhoneButtonSuccessColor, verifyEmailButtonSuccessColor, verifyingPhoneState, verifyingEmailState];
}

class SuccessCreation extends CreateBrandStates {
  SuccessCreation({required CreateBrandStates previousState})
    : super(
        submitting: previousState.submitting,
        mainImage: previousState.mainImage,
        coverImage: previousState.coverImage,
        locationSuccessColor: previousState.locationSuccessColor,
        deliveryTimeFromSuccessColor: previousState.deliveryTimeFromSuccessColor,
        deliveryTimeToSuccessColor: previousState.deliveryTimeToSuccessColor,
        deliveryZonesSuccessColor: previousState.deliveryZonesSuccessColor,
        userTextLocation: previousState.userTextLocation,
        mainImageSuccessColor: previousState.mainImageSuccessColor,
        coverImageSuccessColor: previousState.coverImageSuccessColor,
        deliveryTimeFrom: previousState.deliveryTimeFrom,
        deliveryTimeTo: previousState.deliveryTimeTo,
        deliveryZones: previousState.deliveryZones,
        verifyPhoneButtonSuccessColor: previousState.verifyPhoneButtonSuccessColor,
        verifyEmailButtonSuccessColor: previousState.verifyEmailButtonSuccessColor,
        verifyingPhoneState: previousState.verifyingPhoneState,
        verifyingEmailState: previousState.verifyingEmailState,
      );
}

class VerifyPhoneState extends CreateBrandStates {
  VerifyPhoneState({required CreateBrandStates previousState})
    : super(
        submitting: previousState.submitting,
        mainImage: previousState.mainImage,
        coverImage: previousState.coverImage,
        locationSuccessColor: previousState.locationSuccessColor,
        deliveryTimeFromSuccessColor: previousState.deliveryTimeFromSuccessColor,
        deliveryTimeToSuccessColor: previousState.deliveryTimeToSuccessColor,
        deliveryZonesSuccessColor: previousState.deliveryZonesSuccessColor,
        userTextLocation: previousState.userTextLocation,
        mainImageSuccessColor: previousState.mainImageSuccessColor,
        coverImageSuccessColor: previousState.coverImageSuccessColor,
        deliveryTimeFrom: previousState.deliveryTimeFrom,
        deliveryTimeTo: previousState.deliveryTimeTo,
        deliveryZones: previousState.deliveryZones,
        verifyPhoneButtonSuccessColor: previousState.verifyPhoneButtonSuccessColor,
        verifyEmailButtonSuccessColor: previousState.verifyEmailButtonSuccessColor,
        verifyingPhoneState: previousState.verifyingPhoneState,
        verifyingEmailState: previousState.verifyingEmailState,
      );
}

class VerifyEmailState extends CreateBrandStates {
  VerifyEmailState({required CreateBrandStates previousState})
    : super(
        submitting: previousState.submitting,
        mainImage: previousState.mainImage,
        coverImage: previousState.coverImage,
        locationSuccessColor: previousState.locationSuccessColor,
        deliveryTimeFromSuccessColor: previousState.deliveryTimeFromSuccessColor,
        deliveryTimeToSuccessColor: previousState.deliveryTimeToSuccessColor,
        deliveryZonesSuccessColor: previousState.deliveryZonesSuccessColor,
        userTextLocation: previousState.userTextLocation,
        mainImageSuccessColor: previousState.mainImageSuccessColor,
        coverImageSuccessColor: previousState.coverImageSuccessColor,
        deliveryTimeFrom: previousState.deliveryTimeFrom,
        deliveryTimeTo: previousState.deliveryTimeTo,
        deliveryZones: previousState.deliveryZones,
        verifyPhoneButtonSuccessColor: previousState.verifyPhoneButtonSuccessColor,
        verifyEmailButtonSuccessColor: previousState.verifyEmailButtonSuccessColor,
        verifyingPhoneState: previousState.verifyingPhoneState,
        verifyingEmailState: previousState.verifyingEmailState,
      );
}
