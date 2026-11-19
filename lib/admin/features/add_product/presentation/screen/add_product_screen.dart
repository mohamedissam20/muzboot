// import 'dart:io';

// import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
// import 'package:equatable/equatable.dart';
// import 'package:material_ui/material_ui.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:go_router/go_router.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:shopping/user/core/components/after_loading_custom_widget.dart';
// import 'package:shopping/user/core/components/drop_down_menu.dart';
// import 'package:shopping/user/core/components/shared_button.dart';
// import 'package:shopping/user/features/brand_items/domain/entities/items_screen_parameters_entity.dart';
// import 'package:shopping/user/core/text_form_fields/conditional_name/conditional_name_form_field.dart';
// import 'package:shopping/user/core/text_form_fields/notes_or_description_text_field.dart';
// import 'package:shopping/user/core/text_form_fields/price/cubit/price_form_field_cubit.dart';
// import 'package:shopping/user/core/text_form_fields/price/price_form_field.dart';

// import '../../../../../user/core/components/loading_dialog.dart';
// import '../../../../../user/core/text_form_fields/conditional_name/cubit/conditional_name_form_field_cubit.dart';
// import '../../../../../user/core/text_form_fields/shake.dart';
// import '../../../../../user/core/utils/color_manager.dart';
// import '../../../../../user/core/utils/text_styles.dart';
// import '../controller/add_product_cubit.dart';
// import '../controller/add_product_states.dart';

// class MaxPiecesModel extends Equatable {
//   final bool enableMaxPieces;
//   final double range;
//   final int counter;

//   const MaxPiecesModel({
//     required this.enableMaxPieces,
//     required this.range,
//     required this.counter,
//   });

//   @override
//   List<Object?> get props => [enableMaxPieces, range, counter];
// }

// class AddProductPage extends StatelessWidget {
//   final ItemsScreenParametersEntity itemsScreenParametersEntity;

//   const AddProductPage({super.key, required this.itemsScreenParametersEntity});

//   @override
//   Widget build(BuildContext navigationContext) {
//     AddProductCubit cubit = navigationContext.read<AddProductCubit>();

//     return BlocListener<AddProductCubit, AddProductStates>(
//       listener: (BuildContext listenerContext, AddProductStates state) {
//         if (state is AccessDeniedState) {
//           cubit.showPermissionDialog(
//             context: listenerContext,
//             imageSource: state.imageSource,
//           );
//         }
//         if (state is FinishSubmittingProduct) {
//           navigationContext.pop();
//         }
//       },
//       child: BlocSelector<AddProductCubit, AddProductStates, bool>(
//         selector: (AddProductStates state) => state.submitting,
//         builder: (BuildContext willPopContext, bool startLoading) {
//           return WillPopScope(
//             onWillPop: startLoading
//                 ? () async => false
//                 : () async {
//                     await cubit.backDialog(
//                       context: willPopContext,
//                       navigationContext: navigationContext,
//                     );
//                     return false;
//                   },
//             child: Scaffold(
//               appBar: AppBar(
//                 toolbarHeight: 56.h,
//                 leading: IconButton(
//                   onPressed: startLoading
//                       ? null
//                       : () async {
//                           await cubit.backDialog(
//                             context: willPopContext,
//                             navigationContext: navigationContext,
//                           );
//                         },
//                   padding: EdgeInsetsDirectional.zero,
//                   icon: Icon(
//                     Icons.arrow_back_ios,
//                     size: 24.r,
//                     color: startLoading
//                         ? ColorManager.grey(context: willPopContext)
//                         : ColorManager.themeReverseColor(
//                             context: willPopContext,
//                           ),
//                   ),
//                 ),
//                 title: Text("Add product"),
//                 centerTitle: true,
//               ),
//               body: AfterLoadingCustomWidget<AddProductCubit, AddProductStates>(
//                 selector: (AddProductStates state) => state.startLoadingState,
//                 refreshFunction: () async {
//                   cubit.start(
//                     itemsScreenParametersEntity: itemsScreenParametersEntity,
//                   );
//                 },
//                 builder: (_) => Stack(
//                   children: [
//                     SingleChildScrollView(
//                       child: Padding(
//                         padding: EdgeInsets.all(8.0.w),
//                         child: Column(
//                           children: [
//                             BlocSelector<
//                               AddProductCubit,
//                               AddProductStates,
//                               bool
//                             >(
//                               selector: (AddProductStates state) =>
//                                   state.enableCategories,
//                               builder:
//                                   (
//                                     BuildContext categoryBuilderContext,
//                                     bool enableCategories,
//                                   ) {
//                                     return ConditionalBuilder(
//                                       condition: enableCategories,
//                                       builder: (_) => Row(
//                                         children: [
//                                           Expanded(
//                                             child: ConditionalNameFormField(
//                                               cubit: cubit.categoryName,
//                                               isEnabled: !startLoading,
//                                               fieldLabel: "product category",
//                                             ),
//                                           ),
//                                           if (cubit.categories!.isNotEmpty)
//                                             SizedBox(width: 8.w),
//                                           if (cubit.categories!.isNotEmpty)
//                                             Expanded(
//                                               child: DropDownMenuHelper(
//                                                 enable: !startLoading,
//                                                 context: categoryBuilderContext,
//                                                 dropdownList: cubit.categories!,
//                                                 onSelectedFunction: (value) =>
//                                                     cubit.selectCategory(value),
//                                                 isFullWidth: false,
//                                                 initialSelection: null,
//                                                 label: "Product categories",
//                                                 hasOtherString: false,
//                                                 successColor: true,
//                                               ),
//                                             ),
//                                         ],
//                                       ),
//                                       fallback: (_) =>
//                                           BlocSelector<
//                                             AddProductCubit,
//                                             AddProductStates,
//                                             bool
//                                           >(
//                                             selector:
//                                                 (
//                                                   AddProductStates state,
//                                                 ) => state
//                                                     .categoryChoiceSuccessColor,
//                                             builder:
//                                                 (
//                                                   BuildContext
//                                                   categoryChoiceBuilderContext,
//                                                   bool
//                                                   categoryChoiceSuccessColor,
//                                                 ) {
//                                                   return ShakeWidget(
//                                                     shake: cubit
//                                                         .categoryChoiceShake,
//                                                     child: Row(
//                                                       children: [
//                                                         Expanded(
//                                                           child: DropDownMenuHelper(
//                                                             successColor:
//                                                                 categoryChoiceSuccessColor,
//                                                             enable:
//                                                                 !startLoading,
//                                                             context:
//                                                                 categoryChoiceBuilderContext,
//                                                             dropdownList: cubit
//                                                                 .categories!,
//                                                             hasOtherString:
//                                                                 true,
//                                                             onSelectedFunction:
//                                                                 (value) => cubit
//                                                                     .selectCategory(
//                                                                       value,
//                                                                     ),
//                                                             isFullWidth: true,
//                                                             initialSelection:
//                                                                 cubit
//                                                                     .categoryName
//                                                                     .controller
//                                                                     .text
//                                                                     .isNotEmpty
//                                                                 ? cubit
//                                                                       .categoryName
//                                                                       .controller
//                                                                       .text
//                                                                 : null,
//                                                             label:
//                                                                 "Product categories",
//                                                           ),
//                                                         ),
//                                                       ],
//                                                     ),
//                                                   );
//                                                 },
//                                           ),
//                                     );
//                                   },
//                             ),
//                             SizedBox(height: 8.h),
//                             ConditionalNameFormField(
//                               cubit: cubit.productName,
//                               isEnabled: !startLoading,
//                               fieldLabel: "product name",
//                             ),
//                             SizedBox(height: 8.h),
//                             BlocSelector<
//                               AddProductCubit,
//                               AddProductStates,
//                               List<File>
//                             >(
//                               selector: (AddProductStates state) =>
//                                   state.croppedImages,
//                               builder:
//                                   (
//                                     BuildContext imagesBuilderContext,
//                                     List<File> croppedImages,
//                                   ) {
//                                     return Column(
//                                       children: [
//                                         Container(
//                                           width: 290.r,
//                                           height: 290.r,
//                                           decoration: BoxDecoration(
//                                             border: Border.all(
//                                               color:
//                                                   ColorManager.themeReverseColor(
//                                                     context:
//                                                         imagesBuilderContext,
//                                                   ),
//                                             ),
//                                           ),
//                                           child: Padding(
//                                             padding: EdgeInsets.all(8.0.r),
//                                             child: GestureDetector(
//                                               onTap: croppedImages.isNotEmpty
//                                                   ? null
//                                                   : () {
//                                                       showModalBottomSheet(
//                                                         context:
//                                                             imagesBuilderContext,
//                                                         builder:
//                                                             (
//                                                               BuildContext
//                                                               showModalBottomSheetContext,
//                                                             ) => Container(
//                                                               height: 50.h,
//                                                               color: ColorManager.themeSameColor(
//                                                                 context:
//                                                                     showModalBottomSheetContext,
//                                                               ),
//                                                               child: Row(
//                                                                 children: [
//                                                                   Expanded(
//                                                                     child: Material(
//                                                                       color: ColorManager.themeSameColor(
//                                                                         context:
//                                                                             showModalBottomSheetContext,
//                                                                       ),
//                                                                       child: InkWell(
//                                                                         onTap: () {
//                                                                           Navigator.pop(
//                                                                             showModalBottomSheetContext,
//                                                                           );
//                                                                           cubit.getImage(
//                                                                             imageSource:
//                                                                                 ImageSource.camera,
//                                                                           );
//                                                                         },
//                                                                         child: Center(
//                                                                           child: Text(
//                                                                             'Camera',
//                                                                             style: TextStyles.font15Regular(
//                                                                               context: showModalBottomSheetContext,
//                                                                             ),
//                                                                           ),
//                                                                         ),
//                                                                       ),
//                                                                     ),
//                                                                   ),
//                                                                   Expanded(
//                                                                     child: Material(
//                                                                       color: ColorManager.themeSameColor(
//                                                                         context:
//                                                                             showModalBottomSheetContext,
//                                                                       ),
//                                                                       child: InkWell(
//                                                                         onTap: () {
//                                                                           Navigator.pop(
//                                                                             showModalBottomSheetContext,
//                                                                           );
//                                                                           cubit.getImage(
//                                                                             imageSource:
//                                                                                 ImageSource.gallery,
//                                                                           );
//                                                                         },
//                                                                         child: Center(
//                                                                           child: Text(
//                                                                             'Gallery',
//                                                                             style: TextStyles.font15Regular(
//                                                                               context: showModalBottomSheetContext,
//                                                                             ),
//                                                                           ),
//                                                                         ),
//                                                                       ),
//                                                                     ),
//                                                                   ),
//                                                                 ],
//                                                               ),
//                                                             ),
//                                                       );
//                                                     },
//                                               child: Container(
//                                                 width: 290.r,
//                                                 height: 290.r,
//                                                 decoration: BoxDecoration(
//                                                   border: Border.all(
//                                                     color: Colors.grey,
//                                                   ),
//                                                 ),
//                                                 child: Padding(
//                                                   padding:
//                                                       EdgeInsetsDirectional.all(
//                                                         2.r,
//                                                       ),
//                                                   child: croppedImages.isEmpty
//                                                       ? Center(
//                                                           child:
//                                                               BlocSelector<
//                                                                 AddProductCubit,
//                                                                 AddProductStates,
//                                                                 bool
//                                                               >(
//                                                                 selector:
//                                                                     (
//                                                                       AddProductStates
//                                                                       state,
//                                                                     ) => state
//                                                                         .imageSuccessColor,
//                                                                 builder:
//                                                                     (
//                                                                       _,
//                                                                       bool
//                                                                       imageSuccessColor,
//                                                                     ) {
//                                                                       return ShakeWidget(
//                                                                         shake: cubit
//                                                                             .imageShake,
//                                                                         child: Column(
//                                                                           mainAxisAlignment:
//                                                                               MainAxisAlignment.center,
//                                                                           children: [
//                                                                             Icon(
//                                                                               Icons.add,
//                                                                               size: 30.r,
//                                                                               color: imageSuccessColor
//                                                                                   ? ColorManager.themeReverseColor(
//                                                                                       context: imagesBuilderContext,
//                                                                                     )
//                                                                                   : ColorManager.error(
//                                                                                       context: imagesBuilderContext,
//                                                                                     ),
//                                                                             ),
//                                                                             Text(
//                                                                               "Add Product Image",
//                                                                               style:
//                                                                                   TextStyles.font22Regular(
//                                                                                     context: imagesBuilderContext,
//                                                                                   ).copyWith(
//                                                                                     color: imageSuccessColor
//                                                                                         ? ColorManager.themeReverseColor(
//                                                                                             context: imagesBuilderContext,
//                                                                                           )
//                                                                                         : ColorManager.error(
//                                                                                             context: imagesBuilderContext,
//                                                                                           ),
//                                                                                   ),
//                                                                             ),
//                                                                           ],
//                                                                         ),
//                                                                       );
//                                                                     },
//                                                               ),
//                                                         )
//                                                       : Stack(
//                                                           children: [
//                                                             PageView.builder(
//                                                               controller: cubit
//                                                                   .pageController,
//                                                               onPageChanged:
//                                                                   (pageIndex) {
//                                                                     cubit.selectImage(
//                                                                       pageIndex,
//                                                                     );
//                                                                   },
//                                                               itemBuilder: (_, index) => Stack(
//                                                                 alignment:
//                                                                     Alignment
//                                                                         .topRight,
//                                                                 children: [
//                                                                   Image(
//                                                                     width:
//                                                                         290.r,
//                                                                     height:
//                                                                         290.r,
//                                                                     image: FileImage(
//                                                                       croppedImages[index],
//                                                                     ),
//                                                                     fit: BoxFit
//                                                                         .cover,
//                                                                   ),
//                                                                   SizedBox(
//                                                                     height:
//                                                                         30.r,
//                                                                     width: 30.r,
//                                                                     child: MaterialButton(
//                                                                       minWidth:
//                                                                           0,
//                                                                       padding:
//                                                                           EdgeInsets
//                                                                               .zero,
//                                                                       color: ColorManager.themeReverseColor(
//                                                                         context:
//                                                                             imagesBuilderContext,
//                                                                       ),
//                                                                       onPressed:
//                                                                           startLoading
//                                                                           ? null
//                                                                           : () {
//                                                                               cubit.deletePhoto(
//                                                                                 index,
//                                                                               );
//                                                                               if (croppedImages.length >
//                                                                                   1) {
//                                                                                 if (index >
//                                                                                     0) {
//                                                                                   cubit.pageController.animateToPage(
//                                                                                     index -
//                                                                                         1,
//                                                                                     duration: Duration(
//                                                                                       milliseconds: 400,
//                                                                                     ),
//                                                                                     curve: Curves.decelerate,
//                                                                                   );
//                                                                                   cubit.selectImage(
//                                                                                     index -
//                                                                                         1,
//                                                                                   );
//                                                                                 } else {
//                                                                                   cubit.pageController.animateToPage(
//                                                                                     index +
//                                                                                         1,
//                                                                                     duration: Duration(
//                                                                                       milliseconds: 400,
//                                                                                     ),
//                                                                                     curve: Curves.decelerate,
//                                                                                   );
//                                                                                   cubit.selectImage(
//                                                                                     index +
//                                                                                         1,
//                                                                                   );
//                                                                                 }
//                                                                               }
//                                                                             },
//                                                                       child: Icon(
//                                                                         Icons
//                                                                             .delete,
//                                                                         color: ColorManager.themeSameColor(
//                                                                           context:
//                                                                               imagesBuilderContext,
//                                                                         ),
//                                                                         size: 24
//                                                                             .r,
//                                                                       ),
//                                                                     ),
//                                                                   ),
//                                                                 ],
//                                                               ),
//                                                               itemCount:
//                                                                   croppedImages
//                                                                       .length,
//                                                             ),
//                                                             if (croppedImages
//                                                                     .length >
//                                                                 1)
//                                                               BlocSelector<
//                                                                 AddProductCubit,
//                                                                 AddProductStates,
//                                                                 int
//                                                               >(
//                                                                 selector:
//                                                                     (
//                                                                       AddProductStates
//                                                                       state,
//                                                                     ) => state
//                                                                         .selectedImage,
//                                                                 builder:
//                                                                     (
//                                                                       BuildContext
//                                                                       arrowsBuilderContext,
//                                                                       int
//                                                                       selectedImage,
//                                                                     ) {
//                                                                       return Align(
//                                                                         alignment:
//                                                                             Alignment.center,
//                                                                         child: Row(
//                                                                           children: [
//                                                                             if (selectedImage !=
//                                                                                 0)
//                                                                               SizedBox(
//                                                                                 height: 30.r,
//                                                                                 width: 30.r,
//                                                                                 child: MaterialButton(
//                                                                                   minWidth: 0,
//                                                                                   padding: EdgeInsets.zero,
//                                                                                   color: ColorManager.themeReverseColor(
//                                                                                     context: imagesBuilderContext,
//                                                                                   ),
//                                                                                   onPressed: () {
//                                                                                     cubit.pageController.animateToPage(
//                                                                                       selectedImage -
//                                                                                           1,
//                                                                                       duration: Duration(
//                                                                                         milliseconds: 400,
//                                                                                       ),
//                                                                                       curve: Curves.decelerate,
//                                                                                     );
//                                                                                     cubit.selectImage(
//                                                                                       selectedImage -
//                                                                                           1,
//                                                                                     );
//                                                                                   },
//                                                                                   child: Icon(
//                                                                                     Icons.arrow_back,
//                                                                                     size: 24.r,
//                                                                                     color: ColorManager.themeSameColor(
//                                                                                       context: imagesBuilderContext,
//                                                                                     ),
//                                                                                   ),
//                                                                                 ),
//                                                                               ),
//                                                                             Spacer(),
//                                                                             if (selectedImage !=
//                                                                                 croppedImages.length -
//                                                                                     1)
//                                                                               SizedBox(
//                                                                                 height: 30.r,
//                                                                                 width: 30.r,
//                                                                                 child: MaterialButton(
//                                                                                   minWidth: 0,
//                                                                                   padding: EdgeInsets.zero,
//                                                                                   color: ColorManager.themeReverseColor(
//                                                                                     context: imagesBuilderContext,
//                                                                                   ),
//                                                                                   onPressed: () {
//                                                                                     cubit.pageController.animateToPage(
//                                                                                       selectedImage +
//                                                                                           1,
//                                                                                       duration: Duration(
//                                                                                         milliseconds: 400,
//                                                                                       ),
//                                                                                       curve: Curves.decelerate,
//                                                                                     );
//                                                                                     cubit.selectImage(
//                                                                                       selectedImage +
//                                                                                           1,
//                                                                                     );
//                                                                                   },
//                                                                                   child: Icon(
//                                                                                     Icons.arrow_forward,
//                                                                                     size: 24.r,
//                                                                                     color: ColorManager.themeSameColor(
//                                                                                       context: imagesBuilderContext,
//                                                                                     ),
//                                                                                   ),
//                                                                                 ),
//                                                                               ),
//                                                                           ],
//                                                                         ),
//                                                                       );
//                                                                     },
//                                                               ),
//                                                           ],
//                                                         ),
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                         SizedBox(height: 8.h),
//                                         if (croppedImages.isNotEmpty)
//                                           SharedButton(
//                                             text: "Add more images",
//                                             func: startLoading
//                                                 ? null
//                                                 : () {
//                                                     showModalBottomSheet(
//                                                       context:
//                                                           imagesBuilderContext,
//                                                       builder:
//                                                           (
//                                                             BuildContext
//                                                             showModalBottomSheetContext,
//                                                           ) => Container(
//                                                             height: 50.h,
//                                                             color: ColorManager.themeSameColor(
//                                                               context:
//                                                                   showModalBottomSheetContext,
//                                                             ),
//                                                             child: Row(
//                                                               children: [
//                                                                 Expanded(
//                                                                   child: Material(
//                                                                     color: ColorManager.themeSameColor(
//                                                                       context:
//                                                                           showModalBottomSheetContext,
//                                                                     ),
//                                                                     child: InkWell(
//                                                                       onTap: () {
//                                                                         Navigator.pop(
//                                                                           showModalBottomSheetContext,
//                                                                         );
//                                                                         cubit.getImage(
//                                                                           imageSource:
//                                                                               ImageSource.camera,
//                                                                         );
//                                                                       },
//                                                                       child: Center(
//                                                                         child: Text(
//                                                                           'Camera',
//                                                                           style: TextStyles.font15Regular(
//                                                                             context:
//                                                                                 showModalBottomSheetContext,
//                                                                           ),
//                                                                         ),
//                                                                       ),
//                                                                     ),
//                                                                   ),
//                                                                 ),
//                                                                 Expanded(
//                                                                   child: Material(
//                                                                     color: ColorManager.themeSameColor(
//                                                                       context:
//                                                                           showModalBottomSheetContext,
//                                                                     ),
//                                                                     child: InkWell(
//                                                                       onTap: () {
//                                                                         Navigator.pop(
//                                                                           showModalBottomSheetContext,
//                                                                         );
//                                                                         cubit.getImage(
//                                                                           imageSource:
//                                                                               ImageSource.gallery,
//                                                                         );
//                                                                       },
//                                                                       child: Center(
//                                                                         child: Text(
//                                                                           'Gallery',
//                                                                           style: TextStyles.font15Regular(
//                                                                             context:
//                                                                                 showModalBottomSheetContext,
//                                                                           ),
//                                                                         ),
//                                                                       ),
//                                                                     ),
//                                                                   ),
//                                                                 ),
//                                                               ],
//                                                             ),
//                                                           ),
//                                                     );
//                                                   },
//                                           ),
//                                       ],
//                                     );
//                                   },
//                             ),
//                             SizedBox(height: 8.h),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: PriceFormField(
//                                     cubit: cubit.price,
//                                     isEnabled: !startLoading,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             SizedBox(height: 8.h),
//                             NotesOrDescriptionTextField(
//                               controller: cubit.descriptionController,
//                               enable: !startLoading,
//                               label: 'Product description...',
//                             ),
//                             SizedBox(height: 8.h),
//                             Container(
//                               decoration: BoxDecoration(
//                                 border: Border.all(
//                                   width: 1,
//                                   color: ColorManager.themeReverseColor(
//                                     context: willPopContext,
//                                   ),
//                                 ),
//                                 borderRadius: BorderRadius.circular(5),
//                               ),
//                               padding: EdgeInsetsDirectional.all(8.r),
//                               child: BlocSelector<AddProductCubit, AddProductStates, MaxPiecesModel>(
//                                 selector: (AddProductStates state) =>
//                                     MaxPiecesModel(
//                                       enableMaxPieces: state.enableMaxPieces,
//                                       range: state.range,
//                                       counter: state.counter,
//                                     ),
//                                 builder:
//                                     (
//                                       BuildContext maxPiecesBuilderContext,
//                                       MaxPiecesModel maxPiecesModel,
//                                     ) {
//                                       return Column(
//                                         children: [
//                                           Row(
//                                             mainAxisAlignment:
//                                                 MainAxisAlignment.spaceBetween,
//                                             children: [
//                                               Text(
//                                                 "max pieces",
//                                                 style: TextStyles.font18Bold(
//                                                   context:
//                                                       maxPiecesBuilderContext,
//                                                 ),
//                                               ),
//                                               SizedBox(
//                                                 height: 30.r,
//                                                 width: 30.r,
//                                                 child: Checkbox(
//                                                   value: maxPiecesModel
//                                                       .enableMaxPieces,
//                                                   activeColor: Colors.blue,
//                                                   onChanged: startLoading
//                                                       ? null
//                                                       : (value) {
//                                                           cubit
//                                                               .maxPiecesToggle();
//                                                         },
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                           SizedBox(height: 8.h),
//                                           Row(
//                                             children: [
//                                               Expanded(
//                                                 child: Column(
//                                                   children: [
//                                                     Text(
//                                                       "${maxPiecesModel.range.round()}",
//                                                       style:
//                                                           TextStyles.font18Bold(
//                                                             context:
//                                                                 maxPiecesBuilderContext,
//                                                           ).copyWith(
//                                                             color:
//                                                                 !maxPiecesModel
//                                                                     .enableMaxPieces
//                                                                 ? ColorManager.grey(
//                                                                     context:
//                                                                         maxPiecesBuilderContext,
//                                                                   )
//                                                                 : ColorManager.themeReverseColor(
//                                                                     context:
//                                                                         maxPiecesBuilderContext,
//                                                                   ),
//                                                           ),
//                                                     ),
//                                                     SliderTheme(
//                                                       data:
//                                                           SliderTheme.of(
//                                                             maxPiecesBuilderContext,
//                                                           ).copyWith(
//                                                             overlayShape:
//                                                                 SliderComponentShape
//                                                                     .noOverlay,
//                                                           ),
//                                                       child: Slider(
//                                                         value: maxPiecesModel
//                                                             .range,
//                                                         divisions: 19,
//                                                         max: 190,
//                                                         min: 0,
//                                                         activeColor:
//                                                             ColorManager.themeReverseColor(
//                                                               context:
//                                                                   maxPiecesBuilderContext,
//                                                             ),
//                                                         inactiveColor:
//                                                             ColorManager.grey(
//                                                               context:
//                                                                   maxPiecesBuilderContext,
//                                                             ),
//                                                         thumbColor:
//                                                             !maxPiecesModel
//                                                                 .enableMaxPieces
//                                                             ? ColorManager.grey(
//                                                                 context:
//                                                                     maxPiecesBuilderContext,
//                                                               )
//                                                             : ColorManager.themeReverseColor(
//                                                                 context:
//                                                                     maxPiecesBuilderContext,
//                                                               ),
//                                                         onChanged:
//                                                             startLoading ||
//                                                                 !maxPiecesModel
//                                                                     .enableMaxPieces
//                                                             ? null
//                                                             : (value) {
//                                                                 cubit
//                                                                     .changeLevel(
//                                                                       value,
//                                                                     );
//                                                               },
//                                                       ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                               Container(
//                                                 padding:
//                                                     EdgeInsetsDirectional.all(
//                                                       10.r,
//                                                     ),
//                                                 decoration: BoxDecoration(
//                                                   color: ColorManager.appMainColor(
//                                                     context:
//                                                         maxPiecesBuilderContext,
//                                                   ),
//                                                   border: Border.all(
//                                                     width: 1,
//                                                     color: ColorManager.themeReverseColor(
//                                                       context:
//                                                           maxPiecesBuilderContext,
//                                                     ),
//                                                   ),
//                                                   borderRadius:
//                                                       BorderRadius.circular(
//                                                         10.r,
//                                                       ),
//                                                 ),
//                                                 clipBehavior:
//                                                     Clip.antiAliasWithSaveLayer,
//                                                 child: Row(
//                                                   mainAxisAlignment:
//                                                       MainAxisAlignment.center,
//                                                   children: [
//                                                     GestureDetector(
//                                                       onTap:
//                                                           startLoading ||
//                                                               (maxPiecesModel
//                                                                           .range ==
//                                                                       0 &&
//                                                                   maxPiecesModel
//                                                                           .counter ==
//                                                                       1) ||
//                                                               maxPiecesModel
//                                                                       .counter ==
//                                                                   0 ||
//                                                               !maxPiecesModel
//                                                                   .enableMaxPieces
//                                                           ? null
//                                                           : () {
//                                                               cubit
//                                                                   .counterDecrease();
//                                                             },
//                                                       child: Container(
//                                                         width: 33.r,
//                                                         height: 33.r,
//                                                         decoration: BoxDecoration(
//                                                           borderRadius:
//                                                               BorderRadius.circular(
//                                                                 10.r,
//                                                               ),
//                                                           color:
//                                                               startLoading ||
//                                                                   (maxPiecesModel
//                                                                               .range ==
//                                                                           0 &&
//                                                                       maxPiecesModel
//                                                                               .counter ==
//                                                                           1) ||
//                                                                   maxPiecesModel
//                                                                           .counter ==
//                                                                       0 ||
//                                                                   !maxPiecesModel
//                                                                       .enableMaxPieces
//                                                               ? Colors.grey
//                                                               : ColorManager.themeReverseColor(
//                                                                   context:
//                                                                       maxPiecesBuilderContext,
//                                                                 ),
//                                                         ),
//                                                         clipBehavior: Clip
//                                                             .antiAliasWithSaveLayer,
//                                                         child: Icon(
//                                                           Icons.remove,
//                                                           color:
//                                                               startLoading ||
//                                                                   (maxPiecesModel
//                                                                               .range ==
//                                                                           0 &&
//                                                                       maxPiecesModel
//                                                                               .counter ==
//                                                                           1) ||
//                                                                   maxPiecesModel
//                                                                           .counter ==
//                                                                       0 ||
//                                                                   !maxPiecesModel
//                                                                       .enableMaxPieces
//                                                               ? Colors.white
//                                                               : ColorManager.themeSameColor(
//                                                                   context:
//                                                                       maxPiecesBuilderContext,
//                                                                 ),
//                                                           size: 24.r,
//                                                         ),
//                                                       ),
//                                                     ),
//                                                     SizedBox(width: 6.r),
//                                                     Column(
//                                                       mainAxisAlignment:
//                                                           MainAxisAlignment
//                                                               .center,
//                                                       children: [
//                                                         Text(
//                                                           ' ${maxPiecesModel.counter} ',
//                                                           style:
//                                                               Theme.of(
//                                                                 maxPiecesBuilderContext,
//                                                               ).textTheme.bodyMedium!.copyWith(
//                                                                 color:
//                                                                     !maxPiecesModel
//                                                                         .enableMaxPieces
//                                                                     ? Colors
//                                                                           .grey
//                                                                     : ColorManager.themeReverseColor(
//                                                                         context:
//                                                                             maxPiecesBuilderContext,
//                                                                       ),
//                                                                 fontSize: 25.r,
//                                                               ),
//                                                         ),
//                                                       ],
//                                                     ),
//                                                     SizedBox(width: 6.r),
//                                                     GestureDetector(
//                                                       onTap:
//                                                           startLoading ||
//                                                               maxPiecesModel
//                                                                       .counter >
//                                                                   8 ||
//                                                               !maxPiecesModel
//                                                                   .enableMaxPieces
//                                                           ? null
//                                                           : () {
//                                                               cubit
//                                                                   .counterIncrease();
//                                                             },
//                                                       child: Container(
//                                                         width: 33.r,
//                                                         height: 33.r,
//                                                         decoration: BoxDecoration(
//                                                           borderRadius:
//                                                               BorderRadius.circular(
//                                                                 10.r,
//                                                               ),
//                                                           color:
//                                                               startLoading ||
//                                                                   maxPiecesModel
//                                                                           .counter >
//                                                                       8 ||
//                                                                   !maxPiecesModel
//                                                                       .enableMaxPieces
//                                                               ? Colors.grey
//                                                               : ColorManager.themeSameColor(
//                                                                   context:
//                                                                       maxPiecesBuilderContext,
//                                                                 ),
//                                                         ),
//                                                         clipBehavior: Clip
//                                                             .antiAliasWithSaveLayer,
//                                                         child: Icon(
//                                                           Icons.add,
//                                                           color:
//                                                               startLoading ||
//                                                                   maxPiecesModel
//                                                                           .counter >
//                                                                       8 ||
//                                                                   !maxPiecesModel
//                                                                       .enableMaxPieces
//                                                               ? Colors.white
//                                                               : ColorManager.themeSameColor(
//                                                                   context:
//                                                                       maxPiecesBuilderContext,
//                                                                 ),
//                                                           size: 24.r,
//                                                         ),
//                                                       ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ],
//                                       );
//                                     },
//                               ),
//                             ),
//                             SizedBox(height: 8.h),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   "Product specifies : ",
//                                   style: TextStyles.font18Regular(
//                                     context: willPopContext,
//                                   ),
//                                 ),
//                                 GestureDetector(
//                                   onTap: startLoading
//                                       ? null
//                                       : () {
//                                           cubit.addSpecify();
//                                         },
//                                   child: Row(
//                                     children: [
//                                       Icon(
//                                         Icons.add,
//                                         color: startLoading
//                                             ? ColorManager.grey(
//                                                 context: willPopContext,
//                                               )
//                                             : Colors.blue,
//                                         size: 16.r,
//                                       ),
//                                       Text(
//                                         "Add",
//                                         style:
//                                             TextStyles.font16Regular(
//                                               context: willPopContext,
//                                             ).copyWith(
//                                               color: startLoading
//                                                   ? ColorManager.grey(
//                                                       context: willPopContext,
//                                                     )
//                                                   : Colors.blue,
//                                             ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             BlocSelector<
//                               AddProductCubit,
//                               AddProductStates,
//                               List<ConditionalNameFormFieldCubit>
//                             >(
//                               selector: (AddProductStates state) =>
//                                   state.specifies,
//                               builder:
//                                   (
//                                     BuildContext specifiesContext,
//                                     List<ConditionalNameFormFieldCubit>
//                                     specifies,
//                                   ) {
//                                     return ListView.separated(
//                                       shrinkWrap: true,
//                                       physics: NeverScrollableScrollPhysics(),
//                                       itemBuilder: (_, index) => SpecifyBuilder(
//                                         specifyIndex: index,
//                                         startLoading: startLoading,
//                                       ),
//                                       separatorBuilder: (_, __) =>
//                                           SizedBox(height: 8.h),
//                                       itemCount: specifies.length,
//                                     );
//                                   },
//                             ),
//                             SizedBox(height: 8.h),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   "Product additions : ",
//                                   style: TextStyles.font18Bold(
//                                     context: willPopContext,
//                                   ),
//                                 ),
//                                 GestureDetector(
//                                   onTap: startLoading
//                                       ? null
//                                       : () {
//                                           cubit.addAddition();
//                                         },
//                                   child: Row(
//                                     children: [
//                                       Icon(
//                                         Icons.add,
//                                         color: startLoading
//                                             ? ColorManager.grey(
//                                                 context: willPopContext,
//                                               )
//                                             : Colors.blue,
//                                         size: 16.r,
//                                       ),
//                                       Text(
//                                         "Add",
//                                         style:
//                                             TextStyles.font16Bold(
//                                               context: willPopContext,
//                                             ).copyWith(
//                                               color: startLoading
//                                                   ? ColorManager.grey(
//                                                       context: willPopContext,
//                                                     )
//                                                   : Colors.blue,
//                                             ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             BlocSelector<
//                               AddProductCubit,
//                               AddProductStates,
//                               List<ConditionalNameFormFieldCubit>
//                             >(
//                               selector: (AddProductStates state) =>
//                                   state.additions,
//                               builder:
//                                   (
//                                     BuildContext additionsContext,
//                                     List<ConditionalNameFormFieldCubit>
//                                     additions,
//                                   ) {
//                                     return ListView.separated(
//                                       shrinkWrap: true,
//                                       physics: NeverScrollableScrollPhysics(),
//                                       itemBuilder: (_, index) =>
//                                           AdditionBuilder(
//                                             additionIndex: index,
//                                             startLoading: startLoading,
//                                           ),
//                                       separatorBuilder: (context, index) =>
//                                           SizedBox(height: 8.h),
//                                       itemCount: additions.length,
//                                     );
//                                   },
//                             ),
//                             SizedBox(height: 32.h),
//                             SharedButton(
//                               text: "Submit",
//                               func: () {
//                                 cubit.submit(
//                                   partitionId: "Snacks",
//                                   brandId: "Chips and crisps",
//                                 );
//                               },
//                             ),
//                             if (startLoading) SizedBox(height: 8.h),
//                             if (startLoading) LinearProgressIndicator(),
//                             SizedBox(height: 10.h),
//                           ],
//                         ),
//                       ),
//                     ),
//                     BlocSelector<AddProductCubit, AddProductStates, bool>(
//                       selector: (AddProductStates state) => state.submitting,
//                       builder: (_, bool submitting) {
//                         return ConditionalBuilder(
//                           condition: startLoading,
//                           builder: (_) => Container(
//                             width: double.infinity,
//                             height: double.infinity,
//                             color: Colors.black45,
//                             child: LoadingDialog(),
//                           ),
//                           fallback: (_) => SizedBox.shrink(),
//                         );
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

// class SpecifyBuilder extends StatelessWidget {
//   final int specifyIndex;
//   final bool startLoading;

//   const SpecifyBuilder({
//     super.key,
//     required this.specifyIndex,
//     required this.startLoading,
//   });

//   @override
//   Widget build(BuildContext specifyBuilderContext) {
//     AddProductCubit cubit = specifyBuilderContext.read<AddProductCubit>();
//     return Row(
//       children: [
//         GestureDetector(
//           onTap: startLoading
//               ? null
//               : () {
//                   cubit.removeSpecify(specifyIndex);
//                 },
//           child: Icon(
//             Icons.delete,
//             size: 24.r,
//             color: ColorManager.themeReverseColor(
//               context: specifyBuilderContext,
//             ),
//           ),
//         ),
//         SizedBox(width: 2.w),
//         Expanded(
//           child:
//               BlocSelector<
//                 AddProductCubit,
//                 AddProductStates,
//                 List<ConditionalNameFormFieldCubit>
//               >(
//                 selector: (AddProductStates state) => state.specifies,
//                 builder: (_, List<ConditionalNameFormFieldCubit> specifies) {
//                   return ConditionalNameFormField(
//                     cubit: specifies[specifyIndex],
//                     isEnabled: !startLoading,
//                     fieldLabel: "Specify ${specifyIndex + 1}",
//                   );
//                 },
//               ),
//         ),
//         SizedBox(width: 5.w),
//         Text(
//           ":",
//           style: TextStyle(fontSize: 20.r, fontWeight: FontWeight.bold),
//         ),
//         Expanded(
//           child: Column(
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 children: [
//                   SizedBox(width: 5.w),
//                   Text(
//                     "specify ${specifyIndex + 1} options :",
//                     style: TextStyles.font16Regular(
//                       context: specifyBuilderContext,
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: 2.h),
//               BlocSelector<
//                 AddProductCubit,
//                 AddProductStates,
//                 Map<int, List<ConditionalNameFormFieldCubit>>
//               >(
//                 selector: (AddProductStates state) => state.specifyOptions,
//                 builder:
//                     (
//                       _,
//                       Map<int, List<ConditionalNameFormFieldCubit>>
//                       specifyOptions,
//                     ) {
//                       return ListView.separated(
//                         shrinkWrap: true,
//                         physics: NeverScrollableScrollPhysics(),
//                         itemBuilder: (_, index) => Row(
//                           children: [
//                             SizedBox(width: 5.w),
//                             Expanded(
//                               child: ConditionalNameFormField(
//                                 cubit: specifyOptions[specifyIndex]![index],
//                                 isEnabled: !startLoading,
//                                 fieldLabel: "Option ${index + 1}",
//                               ),
//                             ),
//                             SizedBox(width: 2.w),
//                             GestureDetector(
//                               onTap:
//                                   specifyOptions[specifyIndex]!.length == 1 ||
//                                       startLoading
//                                   ? null
//                                   : () {
//                                       cubit.removeSpecifyOptions(
//                                         specifyIndex,
//                                         index,
//                                       );
//                                     },
//                               child: Icon(
//                                 Icons.delete,
//                                 color: specifyOptions[specifyIndex]!.length == 1
//                                     ? ColorManager.grey(
//                                         context: specifyBuilderContext,
//                                       )
//                                     : ColorManager.themeReverseColor(
//                                         context: specifyBuilderContext,
//                                       ),
//                                 size: 24.r,
//                               ),
//                             ),
//                           ],
//                         ),
//                         separatorBuilder: (_, __) => SizedBox(height: 5.h),
//                         itemCount: specifyOptions[specifyIndex]!.length,
//                       );
//                     },
//               ),
//               SizedBox(height: 2.h),
//               GestureDetector(
//                 onTap: startLoading
//                     ? null
//                     : () {
//                         cubit.addSpecifyOption(specifyIndex);
//                       },
//                 child: Row(
//                   children: [
//                     SizedBox(width: 5.w),
//                     Icon(Icons.add, color: Colors.blue, size: 13.r),
//                     Text(
//                       "Add",
//                       style: TextStyles.font13Regular(
//                         context: specifyBuilderContext,
//                       ).copyWith(color: Colors.blue),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }

// class AdditionBuilder extends StatelessWidget {
//   final int additionIndex;
//   final bool startLoading;

//   const AdditionBuilder({
//     super.key,
//     required this.additionIndex,
//     required this.startLoading,
//   });

//   @override
//   Widget build(BuildContext additionsBuilderContext) {
//     AddProductCubit cubit = additionsBuilderContext.read<AddProductCubit>();

//     return Row(
//       children: [
//         Expanded(
//           child:
//               BlocSelector<
//                 AddProductCubit,
//                 AddProductStates,
//                 List<ConditionalNameFormFieldCubit>
//               >(
//                 selector: (AddProductStates state) => state.additions,
//                 builder: (_, List<ConditionalNameFormFieldCubit> additions) {
//                   return ConditionalNameFormField(
//                     cubit: additions[additionIndex],
//                     isEnabled: !startLoading,
//                     fieldLabel: "Addition ${additionIndex + 1}",
//                   );
//                 },
//               ),
//         ),
//         SizedBox(width: 5.w),
//         Text(
//           ":",
//           style: TextStyle(fontSize: 20.r, fontWeight: FontWeight.bold),
//         ),
//         SizedBox(width: 5.w),
//         Expanded(
//           child:
//               BlocSelector<
//                 AddProductCubit,
//                 AddProductStates,
//                 Map<int, PriceFormFieldCubit>
//               >(
//                 selector: (AddProductStates state) => state.additionsCosts,
//                 builder: (_, Map<int, PriceFormFieldCubit> additionsCosts) {
//                   return PriceFormField(
//                     cubit: additionsCosts[additionIndex]!,
//                     isEnabled: !startLoading,
//                   );
//                 },
//               ),
//         ),
//         SizedBox(width: 2.w),
//         GestureDetector(
//           onTap: startLoading
//               ? null
//               : () {
//                   cubit.removeAddition(additionIndex);
//                 },
//           child: Icon(Icons.delete, size: 24.r),
//         ),
//       ],
//     );
//   }
// }
