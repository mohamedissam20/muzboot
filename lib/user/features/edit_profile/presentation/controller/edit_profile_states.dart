import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shopping/user/features/edit_profile/presentation/screen/edit_profile_screen.dart';

class EditProfileStates extends Equatable{
  static const _unset = Object();

  final bool startLoading;
  final File? croppedImage;
  final bool isPhoneVerifyingDisabled;
  final bool? wrongPin;
  final bool? wrongNewPin;
  final bool canSave;
  final bool isPhoneVerifiedIndexForUi;

  const EditProfileStates({
    required this.startLoading,
    required this.croppedImage,
    required this.isPhoneVerifyingDisabled,
    required this.wrongPin,
    required this.wrongNewPin,
    required this.canSave,
    required this.isPhoneVerifiedIndexForUi,
  });

  factory EditProfileStates.initial(){
    return EditProfileStates(
      startLoading: false,
      croppedImage: null,
      isPhoneVerifyingDisabled: true,
      wrongPin: null,
      wrongNewPin: null,
      canSave: false,
      isPhoneVerifiedIndexForUi: true,
    );
  }

  EditProfileStates copyWith({
    bool? startLoading,
    Object? croppedImage = _unset,
    bool? isPhoneVerifyingDisabled,
    Object? wrongPin = _unset,
    Object? wrongNewPin = _unset,
    bool? canSave,
    bool? isPhoneVerifiedIndexForUi,
  }){
    return EditProfileStates(
      startLoading: startLoading ?? this.startLoading,
      croppedImage: croppedImage == _unset ? this.croppedImage : croppedImage as File?,
      isPhoneVerifyingDisabled: isPhoneVerifyingDisabled ?? this.isPhoneVerifyingDisabled,
      wrongPin: wrongPin == _unset ? this.wrongPin : wrongPin as bool?,
      wrongNewPin: wrongNewPin == _unset ? this.wrongNewPin : wrongNewPin as bool?,
      canSave: canSave ?? this.canSave,
      isPhoneVerifiedIndexForUi: isPhoneVerifiedIndexForUi ?? this.isPhoneVerifiedIndexForUi,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
    croppedImage,
    isPhoneVerifyingDisabled,
    wrongPin,
    wrongNewPin,
    canSave,
    isPhoneVerifiedIndexForUi,
  ];
}

class VerifyPhoneState extends EditProfileStates {
  VerifyPhoneState({
    required EditProfileStates previousState,
  }) : super(
    startLoading: previousState.startLoading,
    croppedImage : previousState.croppedImage,
    isPhoneVerifyingDisabled: previousState.isPhoneVerifyingDisabled,
    wrongPin: previousState.wrongPin,
    wrongNewPin: previousState.wrongNewPin,
    canSave: previousState.canSave,
    isPhoneVerifiedIndexForUi: previousState.isPhoneVerifiedIndexForUi,
  );
}

class SuccessEdit extends EditProfileStates {
  final HomeLayoutValuesModel homeLayoutValuesModel;
  SuccessEdit({
    required this.homeLayoutValuesModel,
    required EditProfileStates previousState,
  }) : super(
    startLoading: previousState.startLoading,
    croppedImage : previousState.croppedImage,
    isPhoneVerifyingDisabled: previousState.isPhoneVerifyingDisabled,
    wrongPin: previousState.wrongPin,
    wrongNewPin: previousState.wrongNewPin,
    canSave: previousState.canSave,
    isPhoneVerifiedIndexForUi: previousState.isPhoneVerifiedIndexForUi,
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
    croppedImage : previousState.croppedImage,
    isPhoneVerifyingDisabled: previousState.isPhoneVerifyingDisabled,
    wrongPin: previousState.wrongPin,
    wrongNewPin: previousState.wrongNewPin,
    canSave: previousState.canSave,
    isPhoneVerifiedIndexForUi: previousState.isPhoneVerifiedIndexForUi,
  );

  @override
  List<Object?> get props => super.props + [timestamp];
}