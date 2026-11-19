// import 'dart:io';

// import 'package:dartz/dartz.dart';
// import 'package:dio/dio.dart';
// import 'package:material_ui/material_ui.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:go_router/go_router.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:permission_handler/permission_handler.dart' as app_settings;
// import 'package:shopping/user/core/failures/failure.dart';
// import 'package:shopping/user/core/failures/media_failures/media_failures.dart';
// import 'package:shopping/user/core/failures/permission_failures/permission_failures.dart';
// import 'package:shopping/user/core/utils/app_constants.dart';
// import 'package:shopping/user/features/brand_items/domain/use_cases/get_categories_use_case.dart';
// import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
// import 'package:shopping/user/core/text_form_fields/conditional_name/cubit/conditional_name_form_field_cubit.dart';
// import '../../../../../user/core/services/local/get_images_helper.dart';
// import '../../../../../user/features/brand_items/domain/entities/category_entity.dart';
// import '../../../../../user/features/brand_items/domain/entities/items_screen_parameters_entity.dart';
// import '../../../../../user/core/text_form_fields/price/cubit/price_form_field_cubit.dart';
// import '../../../../../user/core/components/toast.dart';
// import '../../../../../user/core/utils/color_manager.dart';
// import '../../../../../user/core/utils/text_styles.dart';
// import '../../domain/use_cases/submit_product_use_case.dart';
// import 'add_product_states.dart';
// import 'package:shopping/admin/injection_container.dart' as admin_di;

// class AddProductCubit extends Cubit<AddProductStates> {
//   final GetCategoriesUseCase getCategoriesUseCase;
//   final SubmitProductUseCase submitProductUseCase;

//   AddProductCubit({
//     required this.getCategoriesUseCase,
//     required this.submitProductUseCase,
//   }) : super(AddProductStates.initial());

//   static AddProductCubit get(context) {
//     return BlocProvider.of(context);
//   }

//   ConditionalNameFormFieldCubit categoryName = admin_di
//       .sl<ConditionalNameFormFieldCubit>();
//   ConditionalNameFormFieldCubit productName = admin_di
//       .sl<ConditionalNameFormFieldCubit>();
//   PriceFormFieldCubit price = admin_di.sl<PriceFormFieldCubit>();

//   bool categoryChoiceShake = false;

//   bool imageShake = false;

//   TextEditingController descriptionController = TextEditingController();
//   FocusNode descriptionFocusNode = FocusNode();

//   PageController pageController = PageController();

//   int maxPieces = 1;

//   List<CategoryEntity>? categories;

//   CancelToken? getCategoriesCancelToken;
//   CancelToken? submitProductCancelToken;

//   @override
//   Future<void> close() {
//     getCategoriesCancelToken?.cancel();
//     submitProductCancelToken?.cancel();
//     return super.close();
//   }

//   @override
//   void emit(AddProductStates state) {
//     if (isClosed) return;
//     super.emit(state);
//   }

//   Future<void> start({
//     required ItemsScreenParametersEntity itemsScreenParametersEntity,
//   }) async {
//     emit(state.copyWith(startLoadingState: Loading()));

//     getCategoriesCancelToken?.cancel();
//     getCategoriesCancelToken = CancelToken();

//     final Either<Failure, List<CategoryEntity>> getCategoriesResult =
//         await getCategoriesUseCase.call(
//           partitionId: itemsScreenParametersEntity.partitionId,
//           brandId: itemsScreenParametersEntity.brandEntity.brandName,
//           cancelToken: getCategoriesCancelToken!,
//         );

//     if (getCategoriesResult.isLeft()) {
//       final failure = getCategoriesResult.swap().getOrElse(
//         () => throw Exception(),
//       );
//       return emit(
//         state.copyWith(startLoadingState: FailureLoading(failure.message)),
//       );
//     }

//     categories = getCategoriesResult.getOrElse(() => throw Exception());

//     if (categories!.isNotEmpty) {
//       emit(
//         state.copyWith(
//           enableCategories: false,
//           startLoadingState: SuccessfulLoading(),
//         ),
//       );
//     } else {
//       emit(
//         state.copyWith(
//           enableCategories: true,
//           startLoadingState: SuccessfulLoading(),
//         ),
//       );
//     }
//   }

//   void changeLevel(double value) {
//     maxPieces = (value.round() + state.counter);
//     emit(state.copyWith(range: value, counter: value == 0 ? 1 : state.counter));
//   }

//   void counterDecrease() {
//     maxPieces = (state.range.round() + (state.counter - 1));
//     emit(state.copyWith(counter: state.counter - 1));
//   }

//   void counterIncrease() {
//     maxPieces = (state.range.round() + (state.counter + 1));
//     emit(state.copyWith(counter: state.counter + 1));
//   }

//   void maxPiecesToggle() {
//     emit(state.copyWith(enableMaxPieces: !state.enableMaxPieces));
//   }

//   Future<void> getImage({required ImageSource imageSource}) async {
//     final GetImagesHelper getImagesHelper = admin_di.sl<GetImagesHelper>();
//     final Either<Failure, File> result = await getImagesHelper.getImage(
//       imageSource: imageSource,
//     );

//     return result.fold(
//       (Failure failure) {
//         if (failure is MediaCancelledFailure) {
//           return;
//         } else if (failure is CameraPermissionFailure) {
//           emit(
//             AccessDeniedState(
//               previousState: state,
//               imageSource: ImageSource.camera,
//             ),
//           );
//         } else if (failure is GalleryPermissionFailure) {
//           emit(
//             AccessDeniedState(
//               previousState: state,
//               imageSource: ImageSource.gallery,
//             ),
//           );
//         } else {
//           return showToast(text: failure.message, state: ToastStates.error);
//         }
//       },
//       (File file) {
//         if (pageController.hasClients) {
//           pageController.animateToPage(
//             state.croppedImages.length,
//             duration: Duration(milliseconds: 400),
//             curve: Curves.decelerate,
//           );
//         }
//         emit(
//           state.copyWith(
//             croppedImages: List<File>.from(state.croppedImages)..add(file),
//             selectedImage: state.croppedImages.length,
//             imageSuccessColor: true,
//           ),
//         );
//       },
//     );
//   }

//   void showPermissionDialog({
//     required BuildContext context,
//     required ImageSource imageSource,
//   }) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: Text(
//           imageSource == ImageSource.camera
//               ? "Camera Permission Required"
//               : "Gallery Permission Required",
//         ),
//         content: Text(
//           imageSource == ImageSource.camera
//               ? "Please enable camera access from settings."
//               : "Please enable gallery access from settings.",
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop();
//             },
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop();
//               app_settings.openAppSettings();
//             },
//             child: const Text('Open Settings'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> onSubmitWithoutPhoto() async {
//     imageShake = true;
//     emit(state.copyWith(imageSuccessColor: false, submitting: false));
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       imageShake = false;
//     });
//   }

//   Future<void> backDialog({
//     required BuildContext context,
//     required BuildContext navigationContext,
//   }) async {
//     return showDialog(
//       barrierDismissible: false,
//       context: context,
//       builder: (BuildContext dialogBuilderContext) => AlertDialog(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(20.r),
//         ),
//         backgroundColor: ColorManager.themeSameColor(
//           context: dialogBuilderContext,
//         ),
//         title: Text(
//           'WARNING',
//           style: TextStyles.font24Bold(context: dialogBuilderContext),
//         ),
//         content: Text(
//           "Are you sure that you want to cancel this form ?",
//           maxLines: 3,
//           overflow: TextOverflow.ellipsis,
//           style: TextStyles.font20Regular(context: dialogBuilderContext),
//         ),
//         actions: [
//           GestureDetector(
//             onTap: () {
//               Navigator.pop(dialogBuilderContext); // Close the dialog
//             },
//             child: Text(
//               'cancel',
//               style: TextStyles.font20Bold(
//                 context: dialogBuilderContext,
//               ).copyWith(color: Colors.green),
//             ),
//           ),
//           SizedBox(width: 5),
//           GestureDetector(
//             onTap: () {
//               Navigator.pop(dialogBuilderContext);
//               navigationContext.pop();
//             },
//             child: Text(
//               'yes',
//               style: TextStyles.font20Bold(
//                 context: dialogBuilderContext,
//               ).copyWith(color: Colors.green),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void deletePhoto(int index) {
//     emit(
//       state.copyWith(
//         croppedImages: List<File>.from(state.croppedImages)..removeAt(index),
//       ),
//     );
//   }

//   void selectCategory(String value) {
//     categoryName.controller.text = value;

//     if (value.isEmpty) {
//       emit(
//         state.copyWith(
//           enableCategories: true,
//           categoryChoiceSuccessColor: true,
//         ),
//       );
//     } else {
//       categoryName.emit(categoryName.state.copyWith(isValidField: true));
//       emit(
//         state.copyWith(
//           enableCategories: false,
//           categoryChoiceSuccessColor: true,
//         ),
//       );
//     }
//   }

//   Future<void> submitNoCategoryChoice() async {
//     categoryChoiceShake = true;
//     emit(state.copyWith(categoryChoiceSuccessColor: false, submitting: false));
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       categoryChoiceShake = false;
//     });
//   }

//   void selectImage(int selectedImageIndex) {
//     emit(state.copyWith(selectedImage: selectedImageIndex));
//   }

//   void addSpecifyOption(int specifyIndex) {
//     List<ConditionalNameFormFieldCubit> temp =
//         List<ConditionalNameFormFieldCubit>.from(
//           state.specifyOptions[specifyIndex]!,
//         );
//     temp.add(admin_di.sl<ConditionalNameFormFieldCubit>());
//     emit(
//       state.copyWith(
//         specifyOptions:
//             Map<int, List<ConditionalNameFormFieldCubit>>.of(
//               state.specifyOptions,
//             )..update(specifyIndex, (
//               List<ConditionalNameFormFieldCubit> oldValue,
//             ) {
//               return temp;
//             }),
//       ),
//     );
//   }

//   void removeSpecify(int specifyIndex) {
//     final Map<int, List<ConditionalNameFormFieldCubit>> updatedSpecifyOptions =
//         Map<int, List<ConditionalNameFormFieldCubit>>.of({});

//     int newIndex = 0;
//     for (int oldIndex = 0; oldIndex < state.specifyOptions.length; oldIndex++) {
//       if (oldIndex == specifyIndex) continue;
//       updatedSpecifyOptions[newIndex] = state.specifyOptions[oldIndex]!;
//       newIndex++;
//     }

//     emit(
//       state.copyWith(
//         specifies: List<ConditionalNameFormFieldCubit>.from(state.specifies)
//           ..removeAt(specifyIndex),
//         specifyOptions: updatedSpecifyOptions,
//       ),
//     );
//   }

//   void addSpecify() {
//     List<ConditionalNameFormFieldCubit> temp =
//         List<ConditionalNameFormFieldCubit>.from(state.specifies);
//     temp.add(admin_di.sl<ConditionalNameFormFieldCubit>());
//     Map<int, List<ConditionalNameFormFieldCubit>> temp2 =
//         Map<int, List<ConditionalNameFormFieldCubit>>.of(state.specifyOptions);
//     temp2.addAll({
//       (temp.length - 1): [admin_di.sl<ConditionalNameFormFieldCubit>()],
//     });

//     print(temp.length);
//     print(temp2.length);

//     emit(state.copyWith(specifies: temp, specifyOptions: temp2));
//   }

//   void removeSpecifyOptions(int specifyIndex, int optionIndex) {
//     List<ConditionalNameFormFieldCubit> temp =
//         List<ConditionalNameFormFieldCubit>.from(
//           state.specifyOptions[specifyIndex]!,
//         );
//     temp.removeAt(optionIndex);
//     emit(
//       state.copyWith(
//         specifyOptions:
//             Map<int, List<ConditionalNameFormFieldCubit>>.of(
//               state.specifyOptions,
//             )..update(specifyIndex, (
//               List<ConditionalNameFormFieldCubit> oldValue,
//             ) {
//               return temp;
//             }),
//       ),
//     );
//   }

//   void addAddition() {
//     List<ConditionalNameFormFieldCubit> temp =
//         List<ConditionalNameFormFieldCubit>.from(state.additions);
//     temp.add(admin_di.sl<ConditionalNameFormFieldCubit>());
//     Map<int, PriceFormFieldCubit> temp2 = Map<int, PriceFormFieldCubit>.of(
//       state.additionsCosts,
//     );
//     temp2.addAll({(temp.length - 1): admin_di.sl<PriceFormFieldCubit>()});
//     emit(state.copyWith(additions: temp, additionsCosts: temp2));
//   }

//   void removeAddition(int additionIndex) {
//     final Map<int, PriceFormFieldCubit> newAdditionsCosts =
//         Map<int, PriceFormFieldCubit>.of({});

//     for (int i = 0; i < state.additionsCosts.length; i++) {
//       if (i < additionIndex) {
//         newAdditionsCosts[i] = state.additionsCosts[i]!;
//       } else if (i > additionIndex) {
//         newAdditionsCosts[i - 1] = state.additionsCosts[i]!;
//       }
//     }

//     emit(
//       state.copyWith(
//         additions: List<ConditionalNameFormFieldCubit>.from(state.additions)
//           ..removeAt(additionIndex),
//         additionsCosts: newAdditionsCosts,
//       ),
//     );
//   }

//   bool checkIfConditionalNameFormFieldRepeated({
//     required ConditionalNameFormFieldCubit conditionalNameFormFieldCubit,
//     required bool repeatCondition,
//   }) {
//     if (conditionalNameFormFieldCubit.formKey.currentState != null) {
//       if (conditionalNameFormFieldCubit.formKey.currentState!.validate()) {
//         if (repeatCondition) {
//           conditionalNameFormFieldCubit.isExistsName = true;
//           if (!conditionalNameFormFieldCubit.formKey.currentState!.validate()) {
//             conditionalNameFormFieldCubit.onSubmitInvalidForm();
//           }
//           return true;
//         } else {
//           return false;
//         }
//       } else {
//         conditionalNameFormFieldCubit.onSubmitInvalidForm();
//         return true;
//       }
//     } else {
//       showToast(text: "something went error", state: ToastStates.error);
//       return true;
//     }
//   }

//   bool checkIfWrittenCategoryRepeated() {
//     return checkIfConditionalNameFormFieldRepeated(
//       conditionalNameFormFieldCubit: categoryName,
//       repeatCondition: categories!.any(
//         (category) =>
//             category.categoryName.trim().toLowerCase() ==
//             categoryName.controller.text.trim().toLowerCase(),
//       ),
//     );
//   }

//   bool checkIfSpecifyRepeated({
//     required ConditionalNameFormFieldCubit conditionalNameFormFieldCubit,
//   }) {
//     return checkIfConditionalNameFormFieldRepeated(
//       conditionalNameFormFieldCubit: conditionalNameFormFieldCubit,
//       repeatCondition: sendingSpecifies.keys.any(
//         (specify) =>
//             specify.trim().toLowerCase() ==
//             conditionalNameFormFieldCubit.controller.text.trim().toLowerCase(),
//       ),
//     );
//   }

//   bool checkIfSpecifyOptionRepeated({
//     required ConditionalNameFormFieldCubit conditionalNameFormFieldCubit,
//   }) {
//     return checkIfConditionalNameFormFieldRepeated(
//       conditionalNameFormFieldCubit: conditionalNameFormFieldCubit,
//       repeatCondition: sendingSpecifyOptions.any(
//         (specifyOption) =>
//             specifyOption.trim().toLowerCase() ==
//             conditionalNameFormFieldCubit.controller.text.trim().toLowerCase(),
//       ),
//     );
//   }

//   bool checkIfAdditionRepeated({
//     required ConditionalNameFormFieldCubit conditionalNameFormFieldCubit,
//   }) {
//     return checkIfConditionalNameFormFieldRepeated(
//       conditionalNameFormFieldCubit: conditionalNameFormFieldCubit,
//       repeatCondition: sendingAdditions.keys.any(
//         (addition) =>
//             addition.trim().toLowerCase() ==
//             conditionalNameFormFieldCubit.controller.text.trim().toLowerCase(),
//       ),
//     );
//   }

//   Map<String, List<String>> sendingSpecifies = {};
//   List<String> sendingSpecifyOptions = [];
//   Map<String, double> sendingAdditions = {};

//   Future<void> submit({
//     required String partitionId,
//     required String brandId,
//   }) async {
//     bool isAllFieldsValid = true;

//     if (state.enableCategories) {
//       if (checkIfWrittenCategoryRepeated()) {
//         isAllFieldsValid = false;
//       }
//     } else {
//       if (categoryName.controller.text.isEmpty) {
//         submitNoCategoryChoice();
//         isAllFieldsValid = false;
//       }
//     }

//     // TODO: check if product name is repeated
//     if (true) {
//       isAllFieldsValid = false;
//     }

//     if (state.croppedImages.isEmpty) {
//       onSubmitWithoutPhoto();
//       isAllFieldsValid = false;
//     }

//     if (!price.formKey.currentState!.validate()) {
//       price.onSubmitInvalidForm();
//       isAllFieldsValid = false;
//     }

//     if (state.specifies.isNotEmpty) {
//       sendingSpecifies = <String, List<String>>{};

//       void markSpecifyInvalid(int i) {
//         state.specifies[i].onSubmitInvalidForm();
//         isAllFieldsValid = false;
//       }

//       void markOptionInvalid(int i, int j) {
//         state.specifyOptions[i]![j].onSubmitInvalidForm();
//         isAllFieldsValid = false;
//       }

//       for (int i = 0; i < state.specifies.length; i++) {
//         final specifyCubit = state.specifies[i];
//         final specifyName = specifyCubit.controller.text.trim();

//         final specifyRepeated = checkIfSpecifyRepeated(
//           conditionalNameFormFieldCubit: specifyCubit,
//         );

//         if (!specifyCubit.formKey.currentState!.validate()) {
//           markSpecifyInvalid(i);
//         } else if (specifyRepeated) {
//           specifyCubit.isExistsName = true;
//           if (!specifyCubit.formKey.currentState!.validate()) {
//             specifyCubit.onSubmitInvalidForm();
//           }
//           isAllFieldsValid = false;
//         }

//         sendingSpecifyOptions = <String>[];
//         final optionCubits = state.specifyOptions[i] ?? [];

//         for (int j = 0; j < optionCubits.length; j++) {
//           final optionCubit = optionCubits[j];
//           final optionText = optionCubit.controller.text.trim();
//           final optionRepeated = checkIfSpecifyOptionRepeated(
//             conditionalNameFormFieldCubit: optionCubit,
//           );

//           if (!optionCubit.formKey.currentState!.validate()) {
//             markOptionInvalid(i, j);
//             continue;
//           } else if (optionRepeated) {
//             optionCubit.isExistsName = true;
//             if (!optionCubit.formKey.currentState!.validate()) {
//               optionCubit.onSubmitInvalidForm();
//             }
//             isAllFieldsValid = false;
//             continue;
//           }

//           sendingSpecifyOptions.add(optionText);
//         }

//         if (specifyCubit.formKey.currentState!.validate() && !specifyRepeated) {
//           sendingSpecifies[specifyName] = sendingSpecifyOptions;
//         }
//       }
//     }

//     if (state.additions.isNotEmpty) {
//       sendingAdditions = <String, double>{};

//       void markAdditionInvalid(int k) {
//         state.additions[k].onSubmitInvalidForm();
//         isAllFieldsValid = false;
//       }

//       void markCostInvalid(int k) {
//         state.additionsCosts[k]?.onSubmitInvalidForm();
//         isAllFieldsValid = false;
//       }

//       double? parseCost(String raw) {
//         final normalized = raw.trim().replaceAll('٫', '.').replaceAll(',', '.');
//         return double.tryParse(normalized);
//       }

//       for (int k = 0; k < state.additions.length; k++) {
//         final additionCubit = state.additions[k];
//         final costCubit = state.additionsCosts[k];

//         final name = additionCubit.controller.text.trim();

//         final nameRepeated = checkIfAdditionRepeated(
//           conditionalNameFormFieldCubit: additionCubit,
//         );

//         if (!additionCubit.formKey.currentState!.validate()) {
//           markAdditionInvalid(k);
//         } else if (nameRepeated) {
//           additionCubit.isExistsName = true;
//           if (!additionCubit.formKey.currentState!.validate()) {
//             additionCubit.onSubmitInvalidForm();
//           }
//           isAllFieldsValid = false;
//         }

//         final cost = parseCost(costCubit?.controller.text ?? '');

//         if (!costCubit!.formKey.currentState!.validate() || cost == null) {
//           markCostInvalid(k);
//         }

//         if (additionCubit.formKey.currentState!.validate() && !nameRepeated) {
//           sendingAdditions[name] = cost ?? 0;
//         }
//       }
//     }

//     if (isAllFieldsValid) {
//       submitProductCancelToken?.cancel();
//       submitProductCancelToken = CancelToken();

//       emit(state.copyWith(submitting: true));

//       final ProductEntity tempProductEntity = ProductEntity(
//         productId: null,
//         productFullStars: 0,
//         productHalfStars: 0,
//         productEmptyStars: 0,
//         productDescription: descriptionController.text.trim().isNotEmpty
//             ? descriptionController.text.trim()
//             : null,
//         productImages: null,
//         productName: productName.controller.text.trim(),
//         productPrice: double.parse(price.controller.text.trim()),
//         productPartition: partitionId,
//         productBrand: brandId,
//         productCategory: categoryName.controller.text.trim(),
//         productSpecifies: sendingSpecifies,
//         productAdditions: sendingAdditions,
//         productMaxPieces: state.enableMaxPieces ? maxPieces : null,
//       );

//       final Either<Failure, Unit> submitResult = await submitProductUseCase
//           .call(
//             productEntity: tempProductEntity,
//             images: state.croppedImages,
//             cancelToken: submitProductCancelToken!,
//           );

//       submitResult.fold(
//         (Failure failure) {
//           showToast(text: failure.message, state: ToastStates.error);
//           emit(state.copyWith(submitting: false));
//         },
//         (_) {
//           emit(FinishSubmittingProduct(previousState: state));
//         },
//       );
//     }
//   }
// }
