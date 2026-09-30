import 'dart:io';
import 'package:equatable/equatable.dart';

import '../../../../../core/features/user_data/domain/entities/user_data_entity.dart';

class CreateAccountStates extends Equatable {
  static const _unset = Object();

  final bool startLoading;
  final bool isLocationSet;
  final File? croppedImage;
  final bool isValidPhone;
  final bool isValidCountry;
  final bool isValidCity;
  final bool isPreferToWriteState;
  final String? userTextLocation;
  final bool isVerifiedLocation;

  const CreateAccountStates({
    required this.startLoading,
    required this.isLocationSet,
    required this.croppedImage,
    required this.isValidPhone,
    required this.isValidCountry,
    required this.isValidCity,
    required this.isPreferToWriteState,
    required this.userTextLocation,
    required this.isVerifiedLocation,
  });

  factory CreateAccountStates.initial() {
    return CreateAccountStates(
      startLoading: false,
      isLocationSet: false,
      croppedImage: null,
      isValidPhone: true,
      isValidCountry: true,
      isValidCity: true,
      isPreferToWriteState: false,
      userTextLocation: null,
      isVerifiedLocation: true,
    );
  }

  CreateAccountStates copyWith({
    bool? startLoading,
    bool? isPhoneSet,
    bool? isLocationSet,
    Object? croppedImage = _unset,
    bool? isValidPhone,
    bool? isValidCountry,
    bool? isValidCity,
    bool? isPreferToWriteState,
    Object? userTextLocation = _unset,
    bool? isVerifiedLocation,
  }) {
    return CreateAccountStates(
      startLoading: startLoading ?? this.startLoading,
      isLocationSet: isLocationSet ?? this.isLocationSet,
      croppedImage: croppedImage == _unset
          ? this.croppedImage
          : croppedImage as File?,
      isValidPhone: isValidPhone ?? this.isValidPhone,
      isValidCountry: isValidCountry ?? this.isValidCountry,
      isValidCity: isValidCity ?? this.isValidCity,
      isPreferToWriteState: isPreferToWriteState ?? this.isPreferToWriteState,
      userTextLocation: userTextLocation == _unset
          ? this.userTextLocation
          : userTextLocation as String?,
      isVerifiedLocation: isVerifiedLocation ?? this.isVerifiedLocation,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
    isLocationSet,
    croppedImage,
    isValidPhone,
    isValidCountry,
    isValidCity,
    isPreferToWriteState,
    userTextLocation,
    isVerifiedLocation,
  ];
}

class SuccessCreation extends CreateAccountStates {
  final UserDataEntity userDataEntity;
  SuccessCreation({required CreateAccountStates previousState,required this.userDataEntity})
    : super(
        startLoading: previousState.startLoading,
        isLocationSet: previousState.isLocationSet,
        croppedImage: previousState.croppedImage,
        isValidPhone: previousState.isValidPhone,
        isValidCountry: previousState.isValidCountry,
        isValidCity: previousState.isValidCity,
        isPreferToWriteState: previousState.isPreferToWriteState,
        userTextLocation: previousState.userTextLocation,
        isVerifiedLocation: previousState.isVerifiedLocation,
      );
}
