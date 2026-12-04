import 'dart:io';
import 'package:equatable/equatable.dart';

import '../../../../../core/features/user_data/domain/entities/user_data_entity.dart';

class CreateAccountStates extends Equatable {
  static const unsetValue = Object();

  final bool startLoading;
  final File? croppedImage;
  final bool isValidPhone;
  final bool isValidCountry;
  final bool isValidCity;
  final bool isPreferToWriteState;
  final String? userTextLocation;
  final bool isVerifiedLocation;

  const CreateAccountStates({
    required this.startLoading,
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
    Object? croppedImage = unsetValue,
    bool? isValidPhone,
    bool? isValidCountry,
    bool? isValidCity,
    bool? isPreferToWriteState,
    Object? userTextLocation = unsetValue,
    bool? isVerifiedLocation,
  }) {
    return CreateAccountStates(
      startLoading: startLoading ?? this.startLoading,
      croppedImage: croppedImage == unsetValue
          ? this.croppedImage
          : croppedImage as File?,
      isValidPhone: isValidPhone ?? this.isValidPhone,
      isValidCountry: isValidCountry ?? this.isValidCountry,
      isValidCity: isValidCity ?? this.isValidCity,
      isPreferToWriteState: isPreferToWriteState ?? this.isPreferToWriteState,
      userTextLocation: userTextLocation == unsetValue
          ? this.userTextLocation
          : userTextLocation as String?,
      isVerifiedLocation: isVerifiedLocation ?? this.isVerifiedLocation,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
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
  SuccessCreation({
    required CreateAccountStates previousState,
    required this.userDataEntity,
  }) : super(
         startLoading: previousState.startLoading,
         croppedImage: previousState.croppedImage,
         isValidPhone: previousState.isValidPhone,
         isValidCountry: previousState.isValidCountry,
         isValidCity: previousState.isValidCity,
         isPreferToWriteState: previousState.isPreferToWriteState,
         userTextLocation: previousState.userTextLocation,
         isVerifiedLocation: previousState.isVerifiedLocation,
       );

  @override
  List<Object?> get props => [...super.props, userDataEntity];
}
