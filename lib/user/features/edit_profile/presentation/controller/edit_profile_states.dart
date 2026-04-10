import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shopping/user/features/edit_profile/presentation/screen/edit_profile_screen.dart';

class EditProfileStates extends Equatable {
  static const _unset = Object();

  final bool startLoading;
  final File? croppedImage;
  final bool? wrongPin;
  final bool? wrongNewPin;
  final bool canSave;

  const EditProfileStates({
    required this.startLoading,
    required this.croppedImage,
    required this.wrongPin,
    required this.wrongNewPin,
    required this.canSave,
  });

  factory EditProfileStates.initial() {
    return EditProfileStates(
      startLoading: false,
      croppedImage: null,
      wrongPin: null,
      wrongNewPin: null,
      canSave: false,
    );
  }

  EditProfileStates copyWith({
    bool? startLoading,
    Object? croppedImage = _unset,
    Object? wrongPin = _unset,
    Object? wrongNewPin = _unset,
    bool? canSave,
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
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
    croppedImage,
    wrongPin,
    wrongNewPin,
    canSave,
  ];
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
       );

  @override
  List<Object?> get props => super.props + [timestamp];
}
