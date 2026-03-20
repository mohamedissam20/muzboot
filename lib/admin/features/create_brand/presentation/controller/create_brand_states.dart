import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:shopping/shared/app_constants.dart';

class CreateBrandStates extends Equatable{

  static const _unset = Object();

  final LoadingState startLoading;
  final bool submitting;
  final File? mainImage;
  final File? coverImage;
  final bool isPreferToWriteState;
  final String? userTextLocation;
  final bool isVerifiedLocation;

  const CreateBrandStates({
    required this.startLoading,
    required this.submitting,
    required this.mainImage,
    required this.coverImage,
    required this.isPreferToWriteState,
    required this.userTextLocation,
    required this.isVerifiedLocation,
  });

  factory CreateBrandStates.initial() => CreateBrandStates(
    startLoading: Loading(),
    submitting: false,
    mainImage: null,
    coverImage: null,
    isPreferToWriteState: false,
    userTextLocation: null,
    isVerifiedLocation: true,
  );

   CreateBrandStates copyWith({
    LoadingState? startLoading,
    bool? submitting,
    Object? mainImage = _unset,
    Object? coverImage = _unset,
     bool? isPreferToWriteState,
     Object? userTextLocation = _unset,
     bool? isVerifiedLocation,
  }) {
    return CreateBrandStates(
      startLoading: startLoading ?? this.startLoading,
      submitting: submitting ?? this.submitting,
      mainImage: mainImage == _unset ? this.mainImage : mainImage as File?,
      coverImage: coverImage == _unset ? this.coverImage : coverImage as File?,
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
    submitting,
    mainImage,
    coverImage,
    isPreferToWriteState,
    userTextLocation,
    isVerifiedLocation,
  ];
}

class SuccessCreation extends CreateBrandStates{
  SuccessCreation({required CreateBrandStates previousState}) : super(
    startLoading: previousState.startLoading,
    submitting: previousState.submitting,
    mainImage: previousState.mainImage,
    coverImage: previousState.coverImage,
    isVerifiedLocation: previousState.isVerifiedLocation,
    isPreferToWriteState: previousState.isPreferToWriteState,
    userTextLocation: previousState.userTextLocation,
  );
}
