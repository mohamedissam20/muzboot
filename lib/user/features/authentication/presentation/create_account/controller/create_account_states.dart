import 'dart:io';
import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';

class CreateAccountStates extends Equatable{

  static const _unset = Object();

  final bool startLoading;
  final bool isPhoneVerified;
  final bool isLocationSet;
  final File? croppedImage;
  final bool isValidCountry;
  final bool isValidCity;
  final bool isPreferToWriteState;
  final String? userTextLocation;
  final bool isVerifiedLocation;

  const CreateAccountStates({
    required this.startLoading,
    required this.isPhoneVerified,
    required this.isLocationSet,
    required this.croppedImage,
    required this.isValidCountry,
    required this.isValidCity,
    required this.isPreferToWriteState,
    required this.userTextLocation,
    required this.isVerifiedLocation,
  });

  factory CreateAccountStates.initial(){
    return CreateAccountStates(
      startLoading: false,
      isPhoneVerified: false,
      isLocationSet: false,
      croppedImage: null,
      isValidCountry: true,
      isValidCity: true,
      isPreferToWriteState : false,
      userTextLocation : null,
      isVerifiedLocation : true,
    );
  }

  CreateAccountStates copyWith({
    bool? startLoading,
    bool? isPhoneVerified,
    bool? isPhoneSet,
    bool? isLocationSet,
    Object? croppedImage = _unset,
    bool? isValidCountry,
    bool? isValidCity,
    bool? isPreferToWriteState,
    Object? userTextLocation = _unset,
    bool? isVerifiedLocation,
  }){
    return CreateAccountStates(
      startLoading: startLoading ?? this.startLoading,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      isLocationSet: isLocationSet ?? this.isLocationSet,
      croppedImage: croppedImage == _unset ? this.croppedImage : croppedImage as File?,
      isValidCountry: isValidCountry ?? this.isValidCountry,
      isValidCity: isValidCity ?? this.isValidCity,
      isPreferToWriteState: isPreferToWriteState ?? this.isPreferToWriteState,
      userTextLocation: userTextLocation == _unset ? this.userTextLocation : userTextLocation as String?,
      isVerifiedLocation: isVerifiedLocation ?? this.isVerifiedLocation,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
    isPhoneVerified,
    isLocationSet,
    croppedImage,
    isValidCountry,
    isValidCity,
    isPreferToWriteState,
    userTextLocation,
    isVerifiedLocation,
  ];
}

class AccessDeniedState extends CreateAccountStates{
  final ImageSource imageSource;
  final DateTime timestamp = DateTime.now();
  AccessDeniedState({required CreateAccountStates previousState,required this.imageSource}) : super(
    startLoading: previousState.startLoading,
    isPhoneVerified: previousState.isPhoneVerified,
    isLocationSet: previousState.isLocationSet,
    croppedImage: previousState.croppedImage,
    isValidCountry: previousState.isValidCountry,
    isValidCity: previousState.isValidCity,
    isPreferToWriteState: previousState.isPreferToWriteState,
    userTextLocation: previousState.userTextLocation,
    isVerifiedLocation: previousState.isVerifiedLocation,
  );

  @override
  List<Object?> get props => super.props + [timestamp];
}

class VerifyPhoneState extends CreateAccountStates{
  VerifyPhoneState({required CreateAccountStates previousState}) : super(
    startLoading: previousState.startLoading,
    isPhoneVerified: previousState.isPhoneVerified,
    isLocationSet: previousState.isLocationSet,
    croppedImage: previousState.croppedImage,
    isValidCountry: previousState.isValidCountry,
    isValidCity: previousState.isValidCity,
    isPreferToWriteState: previousState.isPreferToWriteState,
    userTextLocation: previousState.userTextLocation,
    isVerifiedLocation: previousState.isVerifiedLocation,
  );
}

class SuccessCreation extends CreateAccountStates{
  SuccessCreation({required CreateAccountStates previousState}) : super(
    startLoading: previousState.startLoading,
    isPhoneVerified: previousState.isPhoneVerified,
    isLocationSet: previousState.isLocationSet,
    croppedImage: previousState.croppedImage,
    isValidCountry: previousState.isValidCountry,
    isValidCity: previousState.isValidCity,
    isPreferToWriteState: previousState.isPreferToWriteState,
    userTextLocation: previousState.userTextLocation,
    isVerifiedLocation: previousState.isVerifiedLocation,
  );
}