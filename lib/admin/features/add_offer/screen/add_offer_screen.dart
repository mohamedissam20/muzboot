// import 'dart:io';

// import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
// import 'package:equatable/equatable.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
// import 'package:go_router/go_router.dart';
// import 'package:shopping/admin/core/routes.dart';
// import 'package:shopping/admin/features/add_offer/controller/add_offer_cubit.dart';
// import 'package:shopping/admin/features/add_offer/controller/add_offer_states.dart';
// import 'package:shopping/admin/features/submit_offer/domain/entity/submit_offer_screen_entity.dart';
// import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
// import 'package:shopping/user/features/brand_items/domain/entities/items_screen_parameters_entity.dart';
// import '../../../../user/core/components/after_loading_custom_widget.dart';
// import '../../../../user/core/utils/app_constants.dart';
// import '../../../../user/core/components/if_text_big_then_slide.dart';
// import '../../../../user/core/components/shared_button.dart';
// import '../../../../user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
// import '../../../../user/core/text_form_fields/shared_field_components.dart';
// import '../../../../user/core/features/item/presentation/product/product_builder/product_builder.dart';
// import '../../../../user/core/utils/color_manager.dart';
// import '../../../../user/core/utils/text_styles.dart';

// class SearchModel extends Equatable {
//   final String? searchWord;
//   final List<ProductWithRealValues>? searchedItems;

//   const SearchModel({required this.searchWord, required this.searchedItems});

//   @override
//   List<Object?> get props => [searchWord, searchedItems];
// }

// class AddOfferScreen extends StatelessWidget {
//   final ItemsScreenParametersEntity itemsScreenParametersEntity;

//   const AddOfferScreen({super.key, required this.itemsScreenParametersEntity});

//   @override
//   Widget build(BuildContext navigationContext) {
//     AddOfferCubit cubit = navigationContext.read<AddOfferCubit>();

//     return BlocSelector<
//       AddOfferCubit,
//       AddOfferStates,
//       List<OfferProductWithRealProductsValues>
//     >(
//       selector: (AddOfferStates state) => state.selectedProducts,
//       builder:
//           (
//             BuildContext blocSelectorContext,
//             List<OfferProductWithRealProductsValues> selectedProducts,
//           ) {
//             return Scaffold(
//               appBar: AppBar(
//                 leading: BlocSelector<AddOfferCubit, AddOfferStates, bool>(
//                   selector: (AddOfferStates state) => state.isSearchState,
//                   builder:
//                       (BuildContext backButtonContext, bool isSearchState) {
//                         return IconButton(
//                           onPressed: () {
//                             if (isSearchState) {
//                               cubit.cancelSearchState();
//                             } else {
//                               if (selectedProducts.isNotEmpty) {
//                                 cubit.backDialog(
//                                   context: backButtonContext,
//                                   navigationContext: navigationContext,
//                                 );
//                               } else {
//                                 navigationContext.pop();
//                               }
//                             }
//                           },
//                           padding: EdgeInsetsDirectional.zero,
//                           icon: Icon(
//                             Icons.arrow_back_ios,
//                             size: 24.r,
//                             color: ColorManager.themeReverseColor(
//                               context: backButtonContext,
//                             ),
//                           ),
//                         );
//                       },
//                 ),
//                 title: IfTextBigThenSlide(
//                   text: itemsScreenParametersEntity.brandEntity.brandName,
//                   textStyle:
//                       TextStyles.font24SemiBold(
//                         context: navigationContext,
//                       ).copyWith(
//                         color: ColorManager.appMainColor(
//                           context: navigationContext,
//                         ),
//                       ),
//                   ifTextIsNotBig: TextPositionIfNotSliding.center,
//                 ),
//                 actions: [
//                   GestureDetector(
//                     onTap: selectedProducts.isEmpty
//                         ? null
//                         : () async {
//                             final result = await navigationContext.push(
//                               Routes.submitOfferScreen,
//                               extra: SubmitOfferScreenEntity(
//                                 selectedProducts: selectedProducts,
//                                 itemsScreenParametersEntity:
//                                     itemsScreenParametersEntity,
//                               ),
//                             );

//                             if (result != null) {
//                               cubit
//                                   .setSelectedProductsAfterReturnFromSubmitOfferPage(
//                                     result
//                                         as List<
//                                           OfferProductWithRealProductsValues
//                                         >,
//                                   );
//                             }
//                           },
//                     child: Text(
//                       "Next",
//                       style:
//                           TextStyles.font20Regular(
//                             context: blocSelectorContext,
//                           ).copyWith(
//                             color: selectedProducts.isEmpty
//                                 ? ColorManager.grey(
//                                     context: blocSelectorContext,
//                                   )
//                                 : ColorManager.appMainColor(
//                                     context: blocSelectorContext,
//                                   ),
//                           ),
//                     ),
//                   ),
//                   SizedBox(width: 10.w),
//                 ],
//               ),
//               body: AfterLoadingCustomWidget<AddOfferCubit, AddOfferStates>(
//                 selector: (AddOfferStates state) => state.loadingState,
//                 refreshFunction: () async {
//                   await cubit.getCategories(
//                     partitionId: itemsScreenParametersEntity.partitionId,
//                     brandEntity: itemsScreenParametersEntity.brandEntity,
//                   );
//                 },
//                 builder: (_) => BlocSelector<AddOfferCubit, AddOfferStates, bool>(
//                   selector: (AddOfferStates state) => state.isSearchState,
//                   builder: (BuildContext screenContext, bool isSearchState) {
//                     return WillPopScope(
//                       onWillPop: () async {
//                         if (isSearchState) {
//                           cubit.cancelSearchState();
//                         } else if (selectedProducts.isNotEmpty) {
//                           cubit.backDialog(
//                             context: blocSelectorContext,
//                             navigationContext: navigationContext,
//                           );
//                         } else {
//                           navigationContext.pop();
//                         }
//                         return false;
//                       },
//                       child: ConditionalBuilder(
//                         condition: cubit.categories.isNotEmpty,
//                         builder: (_) => RefreshIndicator(
//                           onRefresh: () async {
//                             FocusScope.of(screenContext).unfocus();
//                             cubit.cancelSearchState();
//                             await cubit.getCategories(
//                               partitionId:
//                                   itemsScreenParametersEntity.partitionId,
//                               brandEntity:
//                                   itemsScreenParametersEntity.brandEntity,
//                             );
//                           },
//                           child: SingleChildScrollView(
//                             physics: AlwaysScrollableScrollPhysics(),
//                             child: Column(
//                               children: [
//                                 Padding(
//                                   padding: EdgeInsetsDirectional.only(
//                                     start: 8.r,
//                                     end: 8.r,
//                                     top: 8.r,
//                                   ),
//                                   child: Row(
//                                     children: [
//                                       Expanded(
//                                         child: TextFormField(
//                                           textAlignVertical:
//                                               TextAlignVertical.center,
//                                           enabled: true,
//                                           style: TextStyles.font14Regular(
//                                             context: screenContext,
//                                           ),
//                                           cursorColor:
//                                               ColorManager.appMainColor(
//                                                 context: screenContext,
//                                               ),
//                                           keyboardType: TextInputType.text,
//                                           onChanged: (value) {
//                                             cubit.searchHandle(
//                                               text: value.trim(),
//                                             );
//                                           },
//                                           onTap: () {
//                                             cubit.searchState();
//                                           },
//                                           controller: cubit.controller,
//                                           autofocus: false,
//                                           decoration: InputDecoration(
//                                             isDense: true,
//                                             filled: true,
//                                             isCollapsed: true,
//                                             fillColor:
//                                                 SharedFieldComponents.formFieldFillColor(
//                                                   isEnabled: true,
//                                                   context: screenContext,
//                                                 ),
//                                             enabledBorder:
//                                                 SharedFieldComponents.enableBorder(
//                                                   context: screenContext,
//                                                   isValidField: true,
//                                                 ),
//                                             focusedBorder:
//                                                 SharedFieldComponents.focusedBorder(
//                                                   context: screenContext,
//                                                   isValidField: true,
//                                                 ),
//                                             border:
//                                                 SharedFieldComponents.border(),
//                                             disabledBorder:
//                                                 SharedFieldComponents.disabledBorder(
//                                                   context: screenContext,
//                                                 ),
//                                             prefixIconConstraints: BoxConstraints(
//                                               minHeight: AppConstants
//                                                   .formFieldsAndButtonsHeight,
//                                               maxHeight: AppConstants
//                                                   .formFieldsAndButtonsHeight,
//                                             ),
//                                             prefixIcon: Icon(
//                                               Icons.search,
//                                               color: ColorManager.grey(
//                                                 context: screenContext,
//                                               ),
//                                               size: 16.r,
//                                             ),
//                                             labelText: 'Search items...',
//                                             labelStyle:
//                                                 TextStyles.font14Regular(
//                                                   context: screenContext,
//                                                 ),
//                                           ),
//                                         ),
//                                       ),
//                                       if (isSearchState)
//                                         Padding(
//                                           padding: EdgeInsets.all(8.0.r),
//                                           child: GestureDetector(
//                                             onTap: () {
//                                               cubit.cancelSearchState();
//                                             },
//                                             child: Text(
//                                               'Cancel',
//                                               style: TextStyles.font15Regular(
//                                                 context: screenContext,
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                     ],
//                                   ),
//                                 ),
//                                 if (isSearchState) SizedBox(height: 8.h),
//                                 ConditionalBuilder(
//                                   condition: isSearchState,
//                                   builder: (_) => AfterLoadingCustomWidget<AddOfferCubit, AddOfferStates>(
//                                     selector: (AddOfferStates state) =>
//                                         state.loadingSearchState,
//                                     refreshFunction: () async {
//                                       cubit.searchHandle(
//                                         text: cubit.controller.text.trim(),
//                                       );
//                                     },
//                                     builder: (_) => BlocSelector<AddOfferCubit, AddOfferStates, SearchModel>(
//                                       selector: (AddOfferStates state) =>
//                                           SearchModel(
//                                             searchWord: state.searchWord,
//                                             searchedItems: state.searchedItems,
//                                           ),
//                                       builder:
//                                           (
//                                             BuildContext searchContext,
//                                             SearchModel searchModel,
//                                           ) {
//                                             return ConditionalBuilder(
//                                               condition: searchModel
//                                                   .searchedItems!
//                                                   .isEmpty,
//                                               builder: (_) => Padding(
//                                                 padding: EdgeInsets.all(8.r),
//                                                 child: SizedBox(
//                                                   height:
//                                                       MediaQuery.sizeOf(
//                                                         screenContext,
//                                                       ).height -
//                                                       250.h,
//                                                   child: Column(
//                                                     mainAxisAlignment:
//                                                         MainAxisAlignment
//                                                             .center,
//                                                     children: [
//                                                       Text(
//                                                         searchModel.searchWord!,
//                                                         style:
//                                                             TextStyles.font24Regular(
//                                                               context:
//                                                                   screenContext,
//                                                             ).copyWith(
//                                                               color: ColorManager.grey(
//                                                                 context:
//                                                                     screenContext,
//                                                               ),
//                                                             ),
//                                                       ),
//                                                     ],
//                                                   ),
//                                                 ),
//                                               ),
//                                               fallback: (_) => Padding(
//                                                 padding:
//                                                     EdgeInsetsDirectional.only(
//                                                       start: 11.w,
//                                                       end: 11.w,
//                                                     ),
//                                                 child: MasonryGridView.count(
//                                                   padding: EdgeInsets.zero,
//                                                   shrinkWrap: true,
//                                                   crossAxisCount: 2,
//                                                   mainAxisSpacing: 8.r,
//                                                   crossAxisSpacing: 11.w,
//                                                   itemBuilder:
//                                                       (
//                                                         BuildContext
//                                                         productBuilderContext,
//                                                         int index,
//                                                       ) {
//                                                         return ProductBuilder(
//                                                           product: searchModel
//                                                               .searchedItems![index],
//                                                           isUserScreen: false,
//                                                           addOfferSelectFunction:
//                                                               () => cubit.selectItem(
//                                                                 searchModel
//                                                                     .searchedItems![index],
//                                                                 productBuilderContext,
//                                                               ),
//                                                         );
//                                                       },
//                                                   physics:
//                                                       NeverScrollableScrollPhysics(),
//                                                   itemCount: searchModel
//                                                       .searchedItems!
//                                                       .length,
//                                                 ),
//                                               ),
//                                             );
//                                           },
//                                     ),
//                                   ),
//                                   fallback: (_) => Column(
//                                     children: [
//                                       SizedBox(
//                                         height: 66.r,
//                                         child: Row(
//                                           children: [
//                                             Expanded(
//                                               child: SingleChildScrollView(
//                                                 scrollDirection:
//                                                     Axis.horizontal,
//                                                 child: Row(
//                                                   children: [
//                                                     SizedBox(width: 8.r),
//                                                     ListView.separated(
//                                                       shrinkWrap: true,
//                                                       physics:
//                                                           const BouncingScrollPhysics(),
//                                                       scrollDirection:
//                                                           Axis.horizontal,
//                                                       itemBuilder: (_, index) =>
//                                                           BlocSelector<
//                                                             AddOfferCubit,
//                                                             AddOfferStates,
//                                                             String?
//                                                           >(
//                                                             selector:
//                                                                 (
//                                                                   AddOfferStates
//                                                                   state,
//                                                                 ) => state
//                                                                     .selectedCategory!,
//                                                             builder:
//                                                                 (
//                                                                   BuildContext
//                                                                   categoriesContext,
//                                                                   String?
//                                                                   selectedCategory,
//                                                                 ) {
//                                                                   return GestureDetector(
//                                                                     onTap: () {
//                                                                       cubit.selectCategory(
//                                                                         cubit
//                                                                             .categories[index]
//                                                                             .categoryId,
//                                                                       );
//                                                                     },
//                                                                     child: Center(
//                                                                       child: AnimatedContainer(
//                                                                         duration: Duration(
//                                                                           milliseconds:
//                                                                               300,
//                                                                         ),
//                                                                         decoration: BoxDecoration(
//                                                                           color:
//                                                                               selectedCategory ==
//                                                                                   cubit.categories[index]
//                                                                               ? ColorManager.appMainColor(
//                                                                                   context: categoriesContext,
//                                                                                 )
//                                                                               : ColorManager.appMainColorReverse(
//                                                                                   context: categoriesContext,
//                                                                                 ),
//                                                                           borderRadius: BorderRadius.circular(
//                                                                             25.r,
//                                                                           ),
//                                                                           boxShadow: [
//                                                                             BoxShadow(
//                                                                               color: Colors.black.withOpacity(
//                                                                                 0.05,
//                                                                               ),
//                                                                               blurRadius: 6.r,
//                                                                               offset: Offset(
//                                                                                 0,
//                                                                                 3.r,
//                                                                               ),
//                                                                             ),
//                                                                           ],
//                                                                         ),
//                                                                         height:
//                                                                             50.r,
//                                                                         clipBehavior:
//                                                                             Clip.antiAliasWithSaveLayer,
//                                                                         padding:
//                                                                             EdgeInsets.all(
//                                                                               8.0.r,
//                                                                             ),
//                                                                         child: Center(
//                                                                           child: Text(
//                                                                             cubit.categories[index].categoryName,
//                                                                             style:
//                                                                                 TextStyles.font20Regular(
//                                                                                   context: categoriesContext,
//                                                                                 ).copyWith(
//                                                                                   color:
//                                                                                       selectedCategory ==
//                                                                                           cubit.categories[index]
//                                                                                       ? ColorManager.themeSameColor(
//                                                                                           context: categoriesContext,
//                                                                                         )
//                                                                                       : ColorManager.themeReverseColor(
//                                                                                           context: categoriesContext,
//                                                                                         ),
//                                                                                   fontWeight:
//                                                                                       selectedCategory ==
//                                                                                           cubit.categories[index]
//                                                                                       ? FontWeight.bold
//                                                                                       : FontWeight.normal,
//                                                                                 ),
//                                                                           ),
//                                                                         ),
//                                                                       ),
//                                                                     ),
//                                                                   );
//                                                                 },
//                                                           ),
//                                                       separatorBuilder:
//                                                           (_, __) => SizedBox(
//                                                             width: 8.r,
//                                                           ),
//                                                       itemCount: cubit
//                                                           .categories
//                                                           .length,
//                                                     ),
//                                                     SizedBox(width: 8.r),
//                                                   ],
//                                                 ),
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                       Padding(
//                                         padding: EdgeInsetsDirectional.only(
//                                           start: 11.w,
//                                           end: 11.w,
//                                           bottom: 8.r,
//                                         ),
//                                         child: BlocSelector<AddOfferCubit, AddOfferStates, String>(
//                                           selector: (AddOfferStates state) =>
//                                               state.selectedCategory!,
//                                           builder:
//                                               (
//                                                 BuildContext
//                                                 listsAndLoadMoreButtonBuilderContext,
//                                                 String selectedCategory,
//                                               ) {
//                                                 return ConditionalBuilder(
//                                                   condition: cubit
//                                                       .categoriesProducts[selectedCategory]!
//                                                       .isNotEmpty,
//                                                   builder: (_) =>
//                                                       BlocSelector<
//                                                         AddOfferCubit,
//                                                         AddOfferStates,
//                                                         LoadMoreButtonStatus
//                                                       >(
//                                                         selector:
//                                                             (
//                                                               AddOfferStates
//                                                               state,
//                                                             ) =>
//                                                                 state
//                                                                     .categoryLoadMoreButtonsStatus[selectedCategory] ??
//                                                                 HideButton(),
//                                                         builder:
//                                                             (
//                                                               BuildContext
//                                                               categoryLoadMoreContext,
//                                                               LoadMoreButtonStatus
//                                                               categoryLoadMoreButtonStatus,
//                                                             ) {
//                                                               Widget
//                                                               loadMoreCategoryProductsButton() {
//                                                                 if (categoryLoadMoreButtonStatus
//                                                                     is LoadingButton) {
//                                                                   return Column(
//                                                                     children: [
//                                                                       SizedBox(
//                                                                         height:
//                                                                             8.h,
//                                                                       ),
//                                                                       Platform.isIOS
//                                                                           ? CupertinoActivityIndicator()
//                                                                           : CircularProgressIndicator(),
//                                                                     ],
//                                                                   );
//                                                                 } else if (categoryLoadMoreButtonStatus
//                                                                     is ShowButton) {
//                                                                   return Column(
//                                                                     children: [
//                                                                       SizedBox(
//                                                                         height:
//                                                                             8.h,
//                                                                       ),
//                                                                       SharedButton(
//                                                                         text:
//                                                                             "Load more",
//                                                                         func: () async {
//                                                                           await cubit.loadMoreCategoryProducts(
//                                                                             partitionId:
//                                                                                 itemsScreenParametersEntity.partitionId,
//                                                                             brandId:
//                                                                                 itemsScreenParametersEntity.brandEntity.brandName,
//                                                                             categoryId:
//                                                                                 selectedCategory,
//                                                                           );
//                                                                         },
//                                                                       ),
//                                                                     ],
//                                                                   );
//                                                                 } else if (categoryLoadMoreButtonStatus
//                                                                     is ErrorButton) {
//                                                                   return Center(
//                                                                     child: Column(
//                                                                       mainAxisSize:
//                                                                           MainAxisSize
//                                                                               .min,
//                                                                       children: [
//                                                                         Text(
//                                                                           categoryLoadMoreButtonStatus
//                                                                               .message,
//                                                                           style: TextStyles.font14Regular(
//                                                                             context:
//                                                                                 categoryLoadMoreContext,
//                                                                           ),
//                                                                           textAlign:
//                                                                               TextAlign.center,
//                                                                         ),
//                                                                         GestureDetector(
//                                                                           onTap: () async {
//                                                                             await cubit.loadMoreCategoryProducts(
//                                                                               partitionId: itemsScreenParametersEntity.partitionId,
//                                                                               brandId: itemsScreenParametersEntity.brandEntity.brandName,
//                                                                               categoryId: selectedCategory,
//                                                                             );
//                                                                           },
//                                                                           child: Icon(
//                                                                             Icons.refresh,
//                                                                             size:
//                                                                                 20.r,
//                                                                             color: ColorManager.themeReverseColor(
//                                                                               context: categoryLoadMoreContext,
//                                                                             ),
//                                                                           ),
//                                                                         ),
//                                                                       ],
//                                                                     ),
//                                                                   );
//                                                                 }
//                                                                 return SizedBox.shrink();
//                                                               }

//                                                               return Column(
//                                                                 children: [
//                                                                   MasonryGridView.count(
//                                                                     padding:
//                                                                         EdgeInsets
//                                                                             .zero,
//                                                                     shrinkWrap:
//                                                                         true,
//                                                                     crossAxisCount:
//                                                                         2,
//                                                                     mainAxisSpacing:
//                                                                         8.r,
//                                                                     crossAxisSpacing:
//                                                                         11.w,
//                                                                     itemBuilder:
//                                                                         (
//                                                                           BuildContext
//                                                                           productBuilderContext,
//                                                                           int
//                                                                           index,
//                                                                         ) => ProductBuilder(
//                                                                           product:
//                                                                               cubit.categoriesProducts[selectedCategory]![index],
//                                                                           isUserScreen:
//                                                                               false,
//                                                                           addOfferSelectFunction: () => cubit.selectItem(
//                                                                             cubit.categoriesProducts[selectedCategory]![index],
//                                                                             categoryLoadMoreContext,
//                                                                           ),
//                                                                         ),
//                                                                     physics:
//                                                                         NeverScrollableScrollPhysics(),
//                                                                     itemCount: cubit
//                                                                         .categoriesProducts[selectedCategory]!
//                                                                         .length,
//                                                                   ),
//                                                                   loadMoreCategoryProductsButton(),
//                                                                 ],
//                                                               );
//                                                             },
//                                                       ),
//                                                   fallback: (_) => SizedBox(
//                                                     height:
//                                                         MediaQuery.sizeOf(
//                                                           listsAndLoadMoreButtonBuilderContext,
//                                                         ).height -
//                                                         250.h,
//                                                     child: Column(
//                                                       mainAxisAlignment:
//                                                           MainAxisAlignment
//                                                               .center,
//                                                       children: [
//                                                         Text(
//                                                           "no products in $selectedCategory",
//                                                           style: TextStyles.font24Regular(
//                                                             context:
//                                                                 listsAndLoadMoreButtonBuilderContext,
//                                                           ),
//                                                         ),
//                                                       ],
//                                                     ),
//                                                   ),
//                                                 );
//                                               },
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                         fallback: (_) => Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Expanded(
//                               child: Row(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Text(
//                                     "No categories yet",
//                                     style:
//                                         TextStyles.font24Regular(
//                                           context: screenContext,
//                                         ).copyWith(
//                                           color: ColorManager.grey(
//                                             context: screenContext,
//                                           ),
//                                         ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             );
//           },
//     );
//   }
// }
