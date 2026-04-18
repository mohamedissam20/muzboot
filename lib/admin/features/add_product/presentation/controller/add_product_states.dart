import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

import '../../../../../user/core/text_form_fields/conditional_name/cubit/conditional_name_form_field_cubit.dart';
import '../../../../../user/core/text_form_fields/price/cubit/price_form_field_cubit.dart';

class AddProductStates extends Equatable {
  final LoadingState startLoadingState;
  final bool submitting;
  final bool enableCategories;
  final List<File> croppedImages;
  final int selectedImage;
  final bool enableMaxPieces;
  final double range;
  final int counter;
  final bool categoryChoiceSuccessColor;
  final bool imageSuccessColor;
  final List<ConditionalNameFormFieldCubit> specifies;
  final Map<int, List<ConditionalNameFormFieldCubit>> specifyOptions;
  final List<ConditionalNameFormFieldCubit> additions;
  final Map<int, PriceFormFieldCubit> additionsCosts;

  const AddProductStates({
    required this.startLoadingState,
    required this.submitting,
    required this.enableCategories,
    required this.croppedImages,
    required this.selectedImage,
    required this.enableMaxPieces,
    required this.range,
    required this.counter,
    required this.categoryChoiceSuccessColor,
    required this.imageSuccessColor,
    required this.specifies,
    required this.specifyOptions,
    required this.additions,
    required this.additionsCosts,
  });

  factory AddProductStates.initial() {
    return AddProductStates(
      startLoadingState: Loading(),
      submitting: false,
      enableCategories: true,
      croppedImages: [],
      selectedImage: 0,
      enableMaxPieces: false,
      range: 0,
      counter: 1,
      categoryChoiceSuccessColor: true,
      imageSuccessColor: true,
      specifies: [],
      specifyOptions: {},
      additions: [],
      additionsCosts: {},
    );
  }

  AddProductStates copyWith({
    LoadingState? startLoadingState,
    bool? submitting,
    bool? enableCategories,
    List<File>? croppedImages,
    int? selectedImage,
    bool? enableMaxPieces,
    double? range,
    int? counter,
    bool? categoryChoiceSuccessColor,
    bool? imageSuccessColor,
    List<ConditionalNameFormFieldCubit>? specifies,
    Map<int, List<ConditionalNameFormFieldCubit>>? specifyOptions,
    List<ConditionalNameFormFieldCubit>? additions,
    Map<int, PriceFormFieldCubit>? additionsCosts,
  }) {
    return AddProductStates(
      startLoadingState: startLoadingState ?? this.startLoadingState,
      submitting: submitting ?? this.submitting,
      enableCategories: enableCategories ?? this.enableCategories,
      croppedImages: croppedImages ?? this.croppedImages,
      selectedImage: selectedImage ?? this.selectedImage,
      enableMaxPieces: enableMaxPieces ?? this.enableMaxPieces,
      range: range ?? this.range,
      counter: counter ?? this.counter,
      categoryChoiceSuccessColor:
          categoryChoiceSuccessColor ?? this.categoryChoiceSuccessColor,
      imageSuccessColor: imageSuccessColor ?? this.imageSuccessColor,
      specifies: specifies ?? this.specifies,
      specifyOptions: specifyOptions ?? this.specifyOptions,
      additions: additions ?? this.additions,
      additionsCosts: additionsCosts ?? this.additionsCosts,
    );
  }

  @override
  List<Object?> get props => [
    startLoadingState,
    submitting,
    enableCategories,
    croppedImages,
    selectedImage,
    enableMaxPieces,
    range,
    counter,
    categoryChoiceSuccessColor,
    imageSuccessColor,
    specifies,
    specifyOptions,
    additions,
    additionsCosts,
  ];
}

class AccessDeniedState extends AddProductStates {
  final ImageSource imageSource;
  final DateTime timestamp = DateTime.now();
  AccessDeniedState({
    required AddProductStates previousState,
    required this.imageSource,
  }) : super(
         startLoadingState: previousState.startLoadingState,
         submitting: previousState.submitting,
         enableCategories: previousState.enableCategories,
         croppedImages: previousState.croppedImages,
         selectedImage: previousState.selectedImage,
         enableMaxPieces: previousState.enableMaxPieces,
         range: previousState.range,
         counter: previousState.counter,
         categoryChoiceSuccessColor: previousState.categoryChoiceSuccessColor,
         imageSuccessColor: previousState.imageSuccessColor,
         specifies: previousState.specifies,
         specifyOptions: previousState.specifyOptions,
         additions: previousState.additions,
         additionsCosts: previousState.additionsCosts,
       );

  @override
  List<Object?> get props => super.props + [timestamp];
}

class FinishSubmittingProduct extends AddProductStates {
  FinishSubmittingProduct({required AddProductStates previousState})
    : super(
        startLoadingState: previousState.startLoadingState,
        submitting: previousState.submitting,
        enableCategories: previousState.enableCategories,
        croppedImages: previousState.croppedImages,
        selectedImage: previousState.selectedImage,
        enableMaxPieces: previousState.enableMaxPieces,
        range: previousState.range,
        counter: previousState.counter,
        categoryChoiceSuccessColor: previousState.categoryChoiceSuccessColor,
        imageSuccessColor: previousState.imageSuccessColor,
        specifies: previousState.specifies,
        specifyOptions: previousState.specifyOptions,
        additions: previousState.additions,
        additionsCosts: previousState.additionsCosts,
      );
}
