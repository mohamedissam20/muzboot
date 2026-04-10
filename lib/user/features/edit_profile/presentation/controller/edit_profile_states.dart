import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shopping/user/features/edit_profile/presentation/screen/edit_profile_screen.dart';

enum PhoneVerificationStatus { verified, notVerified, verifying }

class EditProfileStates extends Equatable {
  static const _unset = Object();

  final bool startLoading;
  final File? croppedImage;
  final bool? wrongPin;
  final bool? wrongNewPin;
  final bool canSave;
  final PhoneVerificationStatus phoneVerificationStatus;
  final bool disablePhoneVerificationButton;

  const EditProfileStates({
    required this.startLoading,
    required this.croppedImage,
    required this.wrongPin,
    required this.wrongNewPin,
    required this.canSave,
    required this.phoneVerificationStatus,
    required this.disablePhoneVerificationButton,
  });

  factory EditProfileStates.initial() {
    return EditProfileStates(
      startLoading: false,
      croppedImage: null,
      wrongPin: null,
      wrongNewPin: null,
      canSave: false,
      phoneVerificationStatus: PhoneVerificationStatus.verified,
      disablePhoneVerificationButton: true,
    );
  }

  EditProfileStates copyWith({
    bool? startLoading,
    Object? croppedImage = _unset,
    Object? wrongPin = _unset,
    Object? wrongNewPin = _unset,
    bool? canSave,
    PhoneVerificationStatus? phoneVerificationStatus,
    bool? disablePhoneVerificationButton,
  }) {
    return EditProfileStates(
      startLoading: startLoading ?? this.startLoading,
      croppedImage: croppedImage == _unset
          ? this.croppedImage
          : croppedImage as File?,
      wrongPin: wrongPin == _unset ? this.wrongPin : wrongPin as bool?,
      wrongNewPin: wrongNewPin == _unset
          ? this.wrongNewPin
          : wrongNewPin as bool?,
      canSave: canSave ?? this.canSave,
      phoneVerificationStatus:
          phoneVerificationStatus ?? this.phoneVerificationStatus,
      disablePhoneVerificationButton:
          disablePhoneVerificationButton ?? this.disablePhoneVerificationButton,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
    croppedImage,
    wrongPin,
    wrongNewPin,
    canSave,
    phoneVerificationStatus,
    disablePhoneVerificationButton,
  ];
}

class VerifyPhoneState extends EditProfileStates {
  VerifyPhoneState({required EditProfileStates previousState})
    : super(
        startLoading: previousState.startLoading,
        croppedImage: previousState.croppedImage,
        wrongPin: previousState.wrongPin,
        wrongNewPin: previousState.wrongNewPin,
        canSave: previousState.canSave,
        phoneVerificationStatus: previousState.phoneVerificationStatus,
        disablePhoneVerificationButton:
            previousState.disablePhoneVerificationButton,
      );
}

class SuccessEdit extends EditProfileStates {
  final HomeLayoutValuesModel homeLayoutValuesModel;
  SuccessEdit({
    required this.homeLayoutValuesModel,
    required EditProfileStates previousState,
  }) : super(
         startLoading: previousState.startLoading,
         croppedImage: previousState.croppedImage,
         wrongPin: previousState.wrongPin,
         wrongNewPin: previousState.wrongNewPin,
         canSave: previousState.canSave,
         phoneVerificationStatus: previousState.phoneVerificationStatus,
         disablePhoneVerificationButton:
             previousState.disablePhoneVerificationButton,
       );
}

class AccessDeniedState extends EditProfileStates {
  final ImageSource imageSource;
  final DateTime timestamp = DateTime.now();
  AccessDeniedState({
    required this.imageSource,
    required EditProfileStates previousState,
  }) : super(
         startLoading: previousState.startLoading,
         croppedImage: previousState.croppedImage,
         wrongPin: previousState.wrongPin,
         wrongNewPin: previousState.wrongNewPin,
         canSave: previousState.canSave,
         phoneVerificationStatus: previousState.phoneVerificationStatus,
         disablePhoneVerificationButton:
             previousState.disablePhoneVerificationButton,
       );

  @override
  List<Object?> get props => super.props + [timestamp];
}
