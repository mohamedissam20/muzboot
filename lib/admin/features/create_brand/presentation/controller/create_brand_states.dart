import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:shopping/shared/app_constants.dart';

class CreateBrandStates extends Equatable{

  static const _unset = Object();

  final LoadingState startLoading;
  final bool submitting;
  final File? mainImage;
  final File? coverImage;

  const CreateBrandStates({
    required this.startLoading,
    required this.submitting,
    required this.mainImage,
    required this.coverImage,
  });

  factory CreateBrandStates.initial() => CreateBrandStates(
    startLoading: Loading(),
    submitting: false,
    mainImage: null,
    coverImage: null,
  );

   CreateBrandStates copyWith({
    LoadingState? startLoading,
    bool? submitting,
    Object? mainImage = _unset,
    Object? coverImage = _unset,
  }) {
    return CreateBrandStates(
      startLoading: startLoading ?? this.startLoading,
      submitting: submitting ?? this.submitting,
      mainImage: mainImage == _unset ? this.mainImage : mainImage as File?,
      coverImage: coverImage == _unset ? this.coverImage : coverImage as File?,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
    submitting,
    mainImage,
    coverImage,
  ];
}

class SuccessCreation extends CreateBrandStates{
  SuccessCreation({required CreateBrandStates previousState}) : super(
    startLoading: previousState.startLoading,
    submitting: previousState.submitting,
    mainImage: previousState.mainImage,
    coverImage: previousState.coverImage,
  );
}
