// import 'dart:io';

// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:collection/collection.dart';
// import 'package:dio/dio.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:go_router/go_router.dart';
// import 'package:shopping/admin/features/add_offer/controller/add_offer_states.dart';
// import 'package:shopping/user/core/failures/failure.dart';
// import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
// import 'package:shopping/user/features/brand_items/domain/use_cases/get_categories_use_case.dart';
// import 'package:shopping/user/features/brand_items/domain/use_cases/get_brand_items_data_use_case.dart';
// import 'package:shopping/user/features/brand_items/domain/use_cases/load_more_category_products_use_case.dart';
// import 'package:shopping/user/core/features/searched_products_and_offers/domain/use_cases/get_searched_products_and_offers_use_case.dart';
// import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
// import '../../../../user/core/utils/app_constants.dart';
// import '../../../../user/core/components/if_text_big_then_slide.dart';
// import '../../../../user/core/components/shared_button.dart';
// import '../../../../user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
// import '../../../../user/features/brands/domain/entities/brand_entity.dart';
// import '../../../../user/core/utils/color_manager.dart';
// import '../../../../user/core/utils/contains_arabic.dart';
// import '../../../../user/core/utils/text_styles.dart';
// import '../../../../user/features/brand_items/domain/entities/category_entity.dart';

// class AddOfferCubit extends Cubit<AddOfferStates> {
//   final GetCategoriesUseCase getCategoriesUseCase;
//   final GetCategoryProductsUseCase getCategoryProductsUseCase;
//   final LoadMoreCategoryProductsUseCase loadMoreCategoryProductsUseCase;
//   final GetSearchedProductsAndOffersUseCase getSearchedProductsAndOffersUseCase;

//   AddOfferCubit({
//     required this.getCategoriesUseCase,
//     required this.getCategoryProductsUseCase,
//     required this.loadMoreCategoryProductsUseCase,
//     required this.getSearchedProductsAndOffersUseCase,
//   }) : super(AddOfferStates.initial());

//   CancelToken? getCategoriesCancelToken;

//   void cancelGetCategoriesToken() => getCategoriesCancelToken?.cancel();

//   List<CancelToken> getCategoriesProductsCancelToken = [];

//   void cancelGetCategoriesProductsToken() {
//     for (final CancelToken cancelToken in getCategoriesProductsCancelToken) {
//       cancelToken.cancel();
//     }
//   }

//   CancelToken? loadMoreCategoryProductsCancelToken;
//   CancelToken? getSearchedProductsAndOffersCancelToken;

//   List<CategoryEntity> categories = [];
//   Map<String, List<ProductWithRealValues>> categoriesProducts = {};

//   TextEditingController controller = TextEditingController();

//   @override
//   void emit(AddOfferStates state) {
//     if (isClosed) return;
//     super.emit(state);
//   }

//   @override
//   Future<void> close() {
//     cancelGetCategoriesToken();
//     cancelGetCategoriesProductsToken();
//     getSearchedProductsAndOffersCancelToken?.cancel();
//     loadMoreCategoryProductsCancelToken?.cancel();
//     return super.close();
//   }

//   AddOfferStates failState(Failure failure) {
//     return state.copyWith(loadingState: FailureLoading(failure.message));
//   }

//   Future<void> getCategories({
//     required String partitionId,
//     required BrandEntity brandEntity,
//   }) async {
//     categories = [];
//     categoriesProducts = {};

//     emit(
//       state.copyWith(
//         searchedItems: null,
//         searchWord: null,
//         loadingState: Loading(),
//         categoryLoadMoreButtonsStatus: {},
//         isSearchState: false,
//       ),
//     );

//     getCategoriesCancelToken?.cancel();
//     getCategoriesCancelToken = CancelToken();

//     final gettingCategoriesResult = await getCategoriesUseCase.call(
//       partitionId: partitionId,
//       brandId: brandEntity.brandName,
//       cancelToken: getCategoriesCancelToken!,
//     );

//     cancelGetCategoriesToken();

//     if (gettingCategoriesResult.isLeft()) {
//       final failure = gettingCategoriesResult.swap().getOrElse(
//         () => throw Exception(),
//       );
//       return emit(failState(failure));
//     } else {
//       final List<CategoryEntity> categoriesResult = gettingCategoriesResult
//           .getOrElse(() => throw Exception());
//       categories = categoriesResult;

//       Failure? failure;

//       final categoryButtons = <String, LoadMoreButtonStatus>{};
//       await Future.wait([
        
//       ]);

//       if (failure != null) {
//         return emit(failState(failure!));
//       }

//       emit(
//         state.copyWith(
//           loadingState: SuccessfulLoading(),
//           selectedCategory:
//               state.selectedCategory ?? categories.first.categoryId,
//           categoryLoadMoreButtonsStatus: categoryButtons,
//         ),
//       );
//     }
//   }


//   Future<void> loadMoreCategoryProducts({
//     required String partitionId,
//     required String brandId,
//     required String categoryId,
//   }) async {
//     emit(
//       state.copyWith(
//         categoryLoadMoreButtonsStatus:
//             Map<String, LoadMoreButtonStatus>.of(
//               state.categoryLoadMoreButtonsStatus,
//             )..update(
//               categoryId,
//               (LoadMoreButtonStatus oldValue) => LoadingButton(),
//             ),
//       ),
//     );

//     loadMoreCategoryProductsCancelToken?.cancel();
//     loadMoreCategoryProductsCancelToken = CancelToken();

//     final loadMoreCategoryProductsResult = await loadMoreCategoryProductsUseCase
//         .call(
//           partitionId: partitionId,
//           brandId: brandId,
//           categoryId: categoryId,
//           categoryProductsListLength: categoriesProducts[categoryId]!.length,
//           cancelToken: loadMoreCategoryProductsCancelToken!,
//         );

//     loadMoreCategoryProductsCancelToken?.cancel();

//     if (loadMoreCategoryProductsResult.isLeft()) {
//       final failure = loadMoreCategoryProductsResult.swap().getOrElse(
//         () => throw Exception(),
//       );
//       emit(
//         state.copyWith(
//           categoryLoadMoreButtonsStatus:
//               Map<String, LoadMoreButtonStatus>.of(
//                 state.categoryLoadMoreButtonsStatus,
//               )..update(
//                 categoryId,
//                 (LoadMoreButtonStatus oldValue) => ErrorButton(failure.message),
//               ),
//         ),
//       );
//       return;
//     } else {
//       final data = loadMoreCategoryProductsResult.getOrElse(
//         () => throw Exception(),
//       );
//       categoriesProducts[categoryId]!.addAll(
//         data.products.map((product) => product).toList(),
//       );
//       emit(
//         state.copyWith(
//           categoryLoadMoreButtonsStatus:
//               Map<String, LoadMoreButtonStatus>.of(
//                 state.categoryLoadMoreButtonsStatus,
//               )..update(
//                 categoryId,
//                 (LoadMoreButtonStatus oldValue) => data.loadMoreButtonStatus,
//               ),
//         ),
//       );
//       return;
//     }
//   }

//   void selectCategory(String categoryName) {
//     emit(state.copyWith(selectedCategory: categoryName));
//   }

//   void searchState() {
//     if (!state.isSearchState) {
//       emit(
//         state.copyWith(
//           isSearchState: true,
//           loadingSearchState: SuccessfulLoading(),
//           searchWord: 'search by name',
//           searchedItems: List<ProductWithRealValues>.of([]),
//         ),
//       );
//     }
//   }

//   void cancelSearchState() {
//     FocusManager.instance.primaryFocus!.unfocus();
//     controller.clear();
//     emit(
//       state.copyWith(
//         isSearchState: false,
//         loadingSearchState: SuccessfulLoading(),
//         searchWord: null,
//         searchedItems: null,
//       ),
//     );
//   }

//   Future<void> searchHandle({required String text}) async {
//     getSearchedProductsAndOffersCancelToken?.cancel();
//     getSearchedProductsAndOffersCancelToken = CancelToken();

//     if (text.trim().isEmpty) {
//       if (getSearchedProductsAndOffersCancelToken!.isCancelled) return;
//       emit(
//         state.copyWith(
//           loadingSearchState: SuccessfulLoading(),
//           searchWord: 'search by name',
//           searchedItems: List<ProductWithRealValues>.of([]),
//         ),
//       );
//       return;
//     }

//     emit(
//       state.copyWith(
//         loadingSearchState: Loading(),
//         searchWord: null,
//         searchedItems: null,
//       ),
//     );

//     final result = await getSearchedProductsAndOffersUseCase.call(
//       searchText: text,
//       cancelToken: getSearchedProductsAndOffersCancelToken!,
//     );

//     getSearchedProductsAndOffersCancelToken?.cancel();

//     if (result.isLeft()) {
//       final failure = result.swap().getOrElse(() => throw Exception());
//       if (failure is! CancelledRequestFailure) {
//         emit(
//           state.copyWith(
//             loadingSearchState: FailureLoading(failure.message),
//             searchedItems: null,
//             searchWord: null,
//           ),
//         );
//       }
//       return;
//     }

//     final productsAndOffers = result.getOrElse(() => throw Exception());
//     final List<ProductWithRealValues> searchedItems = productsAndOffers
//         .whereType<ProductWithRealValues>()
//         .toList();
//     emit(
//       state.copyWith(
//         loadingSearchState: SuccessfulLoading(),
//         searchWord: "No results found",
//         searchedItems: searchedItems,
//       ),
//     );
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

//   void selectItem(ProductWithRealValues product, BuildContext context) {
//     PageController pageController = PageController();

//     num productPrice = product.productEntity.productPrice;

//     int selectedImage = 0;

//     int counter = 1;

//     Map<String, dynamic> selectedSpecifics = {};

//     List<bool> selectAllSpecifyOptions = List.filled(
//       product.productEntity.productSpecifies.length,
//       false,
//     );

//     final selectEachOptionInEachSpecify = {
//       for (var specify in product.productEntity.productSpecifies.keys)
//         specify: List.filled(
//           product.productEntity.productSpecifies[specify]!.length,
//           false,
//         ),
//     };

//     Map<String, double> selectedAdditions = {};

//     bool selectAllAdditionsOptions = false;

//     showModalBottomSheet(
//       enableDrag: false,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.only(
//           topLeft: Radius.circular(10.r),
//           topRight: Radius.circular(10.r),
//         ),
//       ),
//       clipBehavior: Clip.antiAliasWithSaveLayer,
//       context: context,
//       isScrollControlled: true,
//       builder: (context) {
//         return Padding(
//           padding: EdgeInsets.only(
//             bottom: MediaQuery.of(
//               context,
//             ).viewInsets.bottom, // Adjust for the keyboard manually
//           ),
//           child: StatefulBuilder(
//             builder: (BuildContext context, StateSetter setState) {
//               return FractionallySizedBox(
//                 heightFactor: 0.8,
//                 child: Container(
//                   color: ColorManager.themeSameColor(context: context),
//                   child: Stack(
//                     children: [
//                       SingleChildScrollView(
//                         child: Column(
//                           children: [
//                             SizedBox(
//                               height:
//                                   MediaQuery.sizeOf(context).height * 0.8 * .6,
//                               width:
//                                   MediaQuery.sizeOf(context).height * 0.8 * .6,
//                               child: Stack(
//                                 children: [
//                                   PageView.builder(
//                                     controller: pageController,
//                                     onPageChanged: (pageIndex) {
//                                       selectedImage = pageIndex;
//                                       setState(() {});
//                                     },
//                                     itemBuilder: (context, index) =>
//                                         CachedNetworkImage(
//                                           imageUrl: product
//                                               .productEntity
//                                               .productImages![index],
//                                           fit: BoxFit.cover,
//                                           placeholder: (context, url) => Center(
//                                             child: Platform.isIOS
//                                                 ? CupertinoActivityIndicator()
//                                                 : CircularProgressIndicator(),
//                                           ),
//                                           errorWidget: (context, url, error) =>
//                                               Center(
//                                                 child: Icon(
//                                                   Icons.broken_image,
//                                                   size: 25.r,
//                                                   color: Colors.grey,
//                                                 ),
//                                               ),
//                                         ),
//                                     itemCount: product
//                                         .productEntity
//                                         .productImages!
//                                         .length,
//                                   ),
//                                   if (product
//                                           .productEntity
//                                           .productImages!
//                                           .length >
//                                       1)
//                                     Padding(
//                                       padding: EdgeInsetsDirectional.symmetric(
//                                         horizontal: 8.0.r,
//                                       ),
//                                       child: Align(
//                                         alignment: Alignment.center,
//                                         child: Row(
//                                           children: [
//                                             if (selectedImage != 0)
//                                               SizedBox(
//                                                 height: 30.r,
//                                                 width: 30.r,
//                                                 child: MaterialButton(
//                                                   minWidth: 0,
//                                                   padding: EdgeInsets.zero,
//                                                   color:
//                                                       ColorManager.themeReverseColor(
//                                                         context: context,
//                                                       ),
//                                                   onPressed: () {
//                                                     pageController
//                                                         .animateToPage(
//                                                           selectedImage - 1,
//                                                           duration: Duration(
//                                                             milliseconds: 400,
//                                                           ),
//                                                           curve:
//                                                               Curves.decelerate,
//                                                         );
//                                                   },
//                                                   child: Icon(
//                                                     Icons.arrow_back,
//                                                     size: 24.r,
//                                                     color:
//                                                         ColorManager.themeSameColor(
//                                                           context: context,
//                                                         ),
//                                                   ),
//                                                 ),
//                                               ),
//                                             Spacer(),
//                                             if (selectedImage !=
//                                                 product
//                                                         .productEntity
//                                                         .productImages!
//                                                         .length -
//                                                     1)
//                                               SizedBox(
//                                                 height: 30.r,
//                                                 width: 30.r,
//                                                 child: MaterialButton(
//                                                   minWidth: 0,
//                                                   padding: EdgeInsets.zero,
//                                                   color:
//                                                       ColorManager.themeSameColor(
//                                                         context: context,
//                                                       ),
//                                                   onPressed: () {
//                                                     pageController
//                                                         .animateToPage(
//                                                           selectedImage + 1,
//                                                           duration: Duration(
//                                                             milliseconds: 400,
//                                                           ),
//                                                           curve:
//                                                               Curves.decelerate,
//                                                         );
//                                                   },
//                                                   child: Icon(
//                                                     Icons.arrow_forward,
//                                                     size: 24.r,
//                                                     color:
//                                                         ColorManager.themeReverseColor(
//                                                           context: context,
//                                                         ),
//                                                   ),
//                                                 ),
//                                               ),
//                                           ],
//                                         ),
//                                       ),
//                                     ),
//                                 ],
//                               ),
//                             ),
//                             Padding(
//                               padding: EdgeInsets.all(10.0.r),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   IfTextBigThenSlide(
//                                     text: product.productEntity.productName,
//                                     textStyle: TextStyles.font35Bold(
//                                       context: context,
//                                     ),
//                                     ifTextIsNotBig:
//                                         TextPositionIfNotSliding.notCenter,
//                                   ),
//                                   SizedBox(height: 8.h),
//                                   Row(
//                                     children: [
//                                       Expanded(
//                                         child: Text(
//                                           product
//                                                   .productEntity
//                                                   .productDescription ??
//                                               "No Description",
//                                           maxLines: 200,
//                                           overflow: TextOverflow.ellipsis,
//                                           textDirection:
//                                               containsArabic(
//                                                 product
//                                                         .productEntity
//                                                         .productDescription ??
//                                                     "No Description",
//                                               )
//                                               ? TextDirection.rtl
//                                               : TextDirection.ltr,
//                                           style:
//                                               TextStyles.font19Regular(
//                                                 context: context,
//                                               ).copyWith(
//                                                 color: ColorManager.grey(
//                                                   context: context,
//                                                 ),
//                                               ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   SizedBox(height: 8.h),
//                                   if (product
//                                       .productEntity
//                                       .productSpecifies
//                                       .isNotEmpty)
//                                     ListView.separated(
//                                       shrinkWrap: true,
//                                       physics: NeverScrollableScrollPhysics(),
//                                       itemBuilder: (context, index) => Column(
//                                         crossAxisAlignment:
//                                             containsArabic(
//                                               product
//                                                   .productEntity
//                                                   .productSpecifies
//                                                   .keys
//                                                   .toList()[index],
//                                             )
//                                             ? CrossAxisAlignment.end
//                                             : CrossAxisAlignment.start,
//                                         children: [
//                                           Row(
//                                             children: [
//                                               Expanded(
//                                                 child: IfTextBigThenSlide(
//                                                   text:
//                                                       "${product.productEntity.productSpecifies.keys.toList()[index]} : ",
//                                                   textStyle:
//                                                       TextStyles.font19Regular(
//                                                         context: context,
//                                                       ),
//                                                   ifTextIsNotBig:
//                                                       TextPositionIfNotSliding
//                                                           .notCenter,
//                                                 ),
//                                               ),
//                                               SizedBox(
//                                                 height: 30.r,
//                                                 width: 30.r,
//                                                 child: Checkbox(
//                                                   value:
//                                                       selectAllSpecifyOptions[index],
//                                                   activeColor: Colors.blue,
//                                                   onChanged: (value) {
//                                                     if (selectAllSpecifyOptions[index]) {
//                                                       selectAllSpecifyOptions[index] =
//                                                           false;
//                                                       selectedSpecifics.remove(
//                                                         product
//                                                             .productEntity
//                                                             .productSpecifies
//                                                             .keys
//                                                             .toList()[index],
//                                                       );
//                                                       selectEachOptionInEachSpecify[product
//                                                               .productEntity
//                                                               .productSpecifies
//                                                               .keys
//                                                               .toList()[index]]!
//                                                           .fillRange(
//                                                             0,
//                                                             selectEachOptionInEachSpecify[product
//                                                                     .productEntity
//                                                                     .productSpecifies
//                                                                     .keys
//                                                                     .toList()[index]]!
//                                                                 .length,
//                                                             false,
//                                                           );
//                                                     } else {
//                                                       selectAllSpecifyOptions[index] =
//                                                           true;
//                                                       selectedSpecifics[product
//                                                               .productEntity
//                                                               .productSpecifies
//                                                               .keys
//                                                               .toList()[index]] =
//                                                           List<String>.from(
//                                                             product
//                                                                 .productEntity
//                                                                 .productSpecifies[product
//                                                                 .productEntity
//                                                                 .productSpecifies
//                                                                 .keys
//                                                                 .toList()[index]],
//                                                           );
//                                                       selectEachOptionInEachSpecify[product
//                                                               .productEntity
//                                                               .productSpecifies
//                                                               .keys
//                                                               .toList()[index]]!
//                                                           .fillRange(
//                                                             0,
//                                                             selectEachOptionInEachSpecify[product
//                                                                     .productEntity
//                                                                     .productSpecifies
//                                                                     .keys
//                                                                     .toList()[index]]!
//                                                                 .length,
//                                                             true,
//                                                           );
//                                                     }
//                                                     setState(() {});
//                                                   },
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                           SizedBox(height: 5.h),
//                                           SizedBox(
//                                             child: Wrap(
//                                               spacing: 10.w,
//                                               runSpacing: 10.h,
//                                               children: List.generate(
//                                                 product
//                                                     .productEntity
//                                                     .productSpecifies[product
//                                                         .productEntity
//                                                         .productSpecifies
//                                                         .keys
//                                                         .toList()[index]]!
//                                                     .length,
//                                                 (index2) => IntrinsicWidth(
//                                                   child: Container(
//                                                     padding:
//                                                         EdgeInsetsDirectional.all(
//                                                           10.r,
//                                                         ),
//                                                     decoration: BoxDecoration(
//                                                       color:
//                                                           ColorManager.appMainColorReverse(
//                                                             context: context,
//                                                           ),
//                                                       borderRadius:
//                                                           BorderRadius.circular(
//                                                             8.r,
//                                                           ),
//                                                     ),
//                                                     clipBehavior: Clip
//                                                         .antiAliasWithSaveLayer,
//                                                     child: Center(
//                                                       child: Column(
//                                                         children: [
//                                                           Row(
//                                                             mainAxisAlignment:
//                                                                 MainAxisAlignment
//                                                                     .end,
//                                                             children: [
//                                                               SizedBox(
//                                                                 height: 30.r,
//                                                                 width: 30.r,
//                                                                 child: Checkbox(
//                                                                   value:
//                                                                       selectEachOptionInEachSpecify[product
//                                                                           .productEntity
//                                                                           .productSpecifies
//                                                                           .keys
//                                                                           .toList()[index]]![index2],
//                                                                   activeColor:
//                                                                       Colors
//                                                                           .blue,
//                                                                   onChanged: (value) {
//                                                                     if (selectEachOptionInEachSpecify[product
//                                                                         .productEntity
//                                                                         .productSpecifies
//                                                                         .keys
//                                                                         .toList()[index]]![index2]) {
//                                                                       selectEachOptionInEachSpecify[product
//                                                                               .productEntity
//                                                                               .productSpecifies
//                                                                               .keys
//                                                                               .toList()[index]]![index2] =
//                                                                           false;
//                                                                       selectedSpecifics[product.productEntity.productSpecifies.keys.toList()[index]]!.remove(
//                                                                         product
//                                                                             .productEntity
//                                                                             .productSpecifies[product
//                                                                             .productEntity
//                                                                             .productSpecifies
//                                                                             .keys
//                                                                             .toList()[index]]![index2],
//                                                                       );
//                                                                       if (selectedSpecifics[product
//                                                                               .productEntity
//                                                                               .productSpecifies
//                                                                               .keys
//                                                                               .toList()[index]]!
//                                                                           .isEmpty) {
//                                                                         selectedSpecifics.remove(
//                                                                           product
//                                                                               .productEntity
//                                                                               .productSpecifies
//                                                                               .keys
//                                                                               .toList()[index],
//                                                                         );
//                                                                       }
//                                                                       selectAllSpecifyOptions[index] =
//                                                                           false;
//                                                                     } else {
//                                                                       selectEachOptionInEachSpecify[product
//                                                                               .productEntity
//                                                                               .productSpecifies
//                                                                               .keys
//                                                                               .toList()[index]]![index2] =
//                                                                           true;
//                                                                       if (selectedSpecifics.keys.toList().contains(
//                                                                         product
//                                                                             .productEntity
//                                                                             .productSpecifies
//                                                                             .keys
//                                                                             .toList()[index],
//                                                                       )) {
//                                                                         selectedSpecifics[product.productEntity.productSpecifies.keys.toList()[index]]!.add(
//                                                                           product
//                                                                               .productEntity
//                                                                               .productSpecifies[product
//                                                                               .productEntity
//                                                                               .productSpecifies
//                                                                               .keys
//                                                                               .toList()[index]]![index2],
//                                                                         );
//                                                                       } else {
//                                                                         selectedSpecifics.addAll({
//                                                                           product.productEntity.productSpecifies.keys.toList()[index]:
//                                                                               [],
//                                                                         });
//                                                                         selectedSpecifics[product.productEntity.productSpecifies.keys.toList()[index]]!.add(
//                                                                           product
//                                                                               .productEntity
//                                                                               .productSpecifies[product
//                                                                               .productEntity
//                                                                               .productSpecifies
//                                                                               .keys
//                                                                               .toList()[index]]![index2],
//                                                                         );
//                                                                       }

//                                                                       if (selectEachOptionInEachSpecify[product
//                                                                               .productEntity
//                                                                               .productSpecifies
//                                                                               .keys
//                                                                               .toList()[index]]!
//                                                                           .every(
//                                                                             (
//                                                                               element,
//                                                                             ) =>
//                                                                                 element,
//                                                                           )) {
//                                                                         selectAllSpecifyOptions[index] =
//                                                                             true;
//                                                                       }
//                                                                     }
//                                                                     setState(
//                                                                       () {},
//                                                                     );
//                                                                   },
//                                                                 ),
//                                                               ),
//                                                             ],
//                                                           ),
//                                                           Text(
//                                                             product
//                                                                 .productEntity
//                                                                 .productSpecifies[product
//                                                                 .productEntity
//                                                                 .productSpecifies
//                                                                 .keys
//                                                                 .toList()[index]]![index2],
//                                                             style:
//                                                                 TextStyles.font19Regular(
//                                                                   context:
//                                                                       context,
//                                                                 ),
//                                                           ),
//                                                         ],
//                                                       ),
//                                                     ),
//                                                   ),
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                       separatorBuilder: (context, index) =>
//                                           SizedBox(height: 10.w),
//                                       itemCount: product
//                                           .productEntity
//                                           .productSpecifies
//                                           .keys
//                                           .toList()
//                                           .length,
//                                     ),
//                                   if (product
//                                       .productEntity
//                                       .productSpecifies
//                                       .isNotEmpty)
//                                     SizedBox(height: 8.h),
//                                   if (product
//                                       .productEntity
//                                       .productAdditions
//                                       .isNotEmpty)
//                                     Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         Row(
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.spaceBetween,
//                                           children: [
//                                             Text(
//                                               "Additions : ",
//                                               style: TextStyles.font19Regular(
//                                                 context: context,
//                                               ),
//                                             ),
//                                             SizedBox(
//                                               height: 30.r,
//                                               width: 30.r,
//                                               child: Checkbox(
//                                                 value:
//                                                     selectAllAdditionsOptions,
//                                                 activeColor: Colors.blue,
//                                                 onChanged: (value) {
//                                                   if (selectAllAdditionsOptions) {
//                                                     selectAllAdditionsOptions =
//                                                         false;
//                                                     selectedAdditions = {};
//                                                   } else {
//                                                     selectAllAdditionsOptions =
//                                                         true;
//                                                     selectedAdditions =
//                                                         Map<
//                                                           String,
//                                                           double
//                                                         >.from(
//                                                           product
//                                                               .productEntity
//                                                               .productAdditions,
//                                                         );
//                                                   }
//                                                   setState(() {});
//                                                 },
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                         SizedBox(height: 5.h),
//                                         SizedBox(
//                                           child: Wrap(
//                                             spacing: 10.w,
//                                             runSpacing: 10.h,
//                                             children: List.generate(
//                                               product
//                                                   .productEntity
//                                                   .productAdditions
//                                                   .length,
//                                               (index) => IntrinsicWidth(
//                                                 child: Container(
//                                                   padding:
//                                                       EdgeInsetsDirectional.all(
//                                                         10.r,
//                                                       ),
//                                                   decoration: BoxDecoration(
//                                                     color:
//                                                         ColorManager.appMainColor(
//                                                           context: context,
//                                                         ),
//                                                     borderRadius:
//                                                         BorderRadius.circular(
//                                                           8.r,
//                                                         ),
//                                                   ),
//                                                   clipBehavior: Clip
//                                                       .antiAliasWithSaveLayer,
//                                                   child: Center(
//                                                     child: Column(
//                                                       children: [
//                                                         Row(
//                                                           mainAxisAlignment:
//                                                               MainAxisAlignment
//                                                                   .end,
//                                                           children: [
//                                                             SizedBox(
//                                                               height: 30.r,
//                                                               width: 30.r,
//                                                               child: Checkbox(
//                                                                 value: selectedAdditions
//                                                                     .keys
//                                                                     .toList()
//                                                                     .contains(
//                                                                       product
//                                                                           .productEntity
//                                                                           .productAdditions
//                                                                           .keys
//                                                                           .toList()[index],
//                                                                     ),
//                                                                 activeColor:
//                                                                     Colors.blue,
//                                                                 onChanged: (value) {
//                                                                   if (selectedAdditions
//                                                                       .keys
//                                                                       .toList()
//                                                                       .contains(
//                                                                         product
//                                                                             .productEntity
//                                                                             .productAdditions
//                                                                             .keys
//                                                                             .toList()[index],
//                                                                       )) {
//                                                                     selectedAdditions.remove(
//                                                                       product
//                                                                           .productEntity
//                                                                           .productAdditions
//                                                                           .keys
//                                                                           .toList()[index],
//                                                                     );
//                                                                     selectAllAdditionsOptions =
//                                                                         false;
//                                                                   } else {
//                                                                     selectedAdditions.addAll({
//                                                                       product
//                                                                           .productEntity
//                                                                           .productAdditions
//                                                                           .keys
//                                                                           .toList()[index]: product
//                                                                           .productEntity
//                                                                           .productAdditions[product.productEntity.productAdditions.keys.toList()[index]],
//                                                                     });
//                                                                     if (selectedAdditions
//                                                                             .length ==
//                                                                         product
//                                                                             .productEntity
//                                                                             .productAdditions
//                                                                             .length) {
//                                                                       selectAllAdditionsOptions =
//                                                                           true;
//                                                                     }
//                                                                   }
//                                                                   setState(
//                                                                     () {},
//                                                                   );
//                                                                 },
//                                                               ),
//                                                             ),
//                                                           ],
//                                                         ),
//                                                         Text(
//                                                           "${product.productEntity.productAdditions.keys.toList()[index]}\n${product.productEntity.productAdditions[product.productEntity.productAdditions.keys.toList()[index]]} EGP",
//                                                           textAlign:
//                                                               TextAlign.center,
//                                                           style:
//                                                               TextStyles.font19Regular(
//                                                                 context:
//                                                                     context,
//                                                               ),
//                                                         ),
//                                                       ],
//                                                     ),
//                                                   ),
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   if (product
//                                       .productEntity
//                                       .productAdditions
//                                       .isNotEmpty)
//                                     SizedBox(height: 8.h),
//                                   Column(
//                                     children: [
//                                       Row(
//                                         children: [
//                                           Text(
//                                             "offer pieces : ",
//                                             style: TextStyles.font18Bold(
//                                               context: context,
//                                             ),
//                                           ),
//                                           SizedBox(width: 10),
//                                           Container(
//                                             padding: EdgeInsetsDirectional.all(
//                                               10.r,
//                                             ),
//                                             decoration: BoxDecoration(
//                                               color: ColorManager.appMainColor(
//                                                 context: context,
//                                               ),
//                                               border: Border.all(
//                                                 width: 1,
//                                                 color:
//                                                     ColorManager.themeSameColor(
//                                                       context: context,
//                                                     ),
//                                               ),
//                                               borderRadius:
//                                                   BorderRadius.circular(10.r),
//                                             ),
//                                             clipBehavior:
//                                                 Clip.antiAliasWithSaveLayer,
//                                             child: Row(
//                                               mainAxisAlignment:
//                                                   MainAxisAlignment.center,
//                                               children: [
//                                                 GestureDetector(
//                                                   onTap: counter < 2
//                                                       ? null
//                                                       : () {
//                                                           counter = counter - 1;
//                                                           productPrice =
//                                                               product
//                                                                   .productEntity
//                                                                   .productPrice *
//                                                               counter;
//                                                           setState(() {});
//                                                         },
//                                                   child: Container(
//                                                     width: 33.r,
//                                                     height: 33.r,
//                                                     decoration: BoxDecoration(
//                                                       borderRadius:
//                                                           BorderRadius.circular(
//                                                             10.r,
//                                                           ),
//                                                       color: counter < 2
//                                                           ? Colors.grey
//                                                           : ColorManager.themeSameColor(
//                                                               context: context,
//                                                             ),
//                                                     ),
//                                                     clipBehavior: Clip
//                                                         .antiAliasWithSaveLayer,
//                                                     child: Icon(
//                                                       Icons.remove,
//                                                       color:
//                                                           ColorManager.themeReverseColor(
//                                                             context: context,
//                                                           ),
//                                                       size: 24.r,
//                                                     ),
//                                                   ),
//                                                 ),
//                                                 SizedBox(width: 6.w),
//                                                 Column(
//                                                   mainAxisAlignment:
//                                                       MainAxisAlignment.center,
//                                                   children: [
//                                                     Text(
//                                                       ' $counter ',
//                                                       style:
//                                                           TextStyles.font25Regular(
//                                                             context: context,
//                                                           ).copyWith(
//                                                             color:
//                                                                 ColorManager.themeSameColor(
//                                                                   context:
//                                                                       context,
//                                                                 ),
//                                                           ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                                 SizedBox(width: 6.w),
//                                                 GestureDetector(
//                                                   onTap: () {
//                                                     counter = counter + 1;
//                                                     productPrice =
//                                                         product
//                                                             .productEntity
//                                                             .productPrice *
//                                                         counter;
//                                                     setState(() {});
//                                                   },
//                                                   child: Container(
//                                                     width: 33.r,
//                                                     height: 33.r,
//                                                     decoration: BoxDecoration(
//                                                       borderRadius:
//                                                           BorderRadius.circular(
//                                                             10.r,
//                                                           ),
//                                                       color:
//                                                           ColorManager.themeSameColor(
//                                                             context: context,
//                                                           ),
//                                                     ),
//                                                     clipBehavior: Clip
//                                                         .antiAliasWithSaveLayer,
//                                                     child: Icon(
//                                                       Icons.add,
//                                                       color:
//                                                           ColorManager.themeReverseColor(
//                                                             context: context,
//                                                           ),
//                                                       size: 24.r,
//                                                     ),
//                                                   ),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ],
//                                   ),
//                                   SizedBox(height: 8.h),
//                                   Text(
//                                     "Total Price : ${productPrice.toStringAsFixed(1)} EGP",
//                                     textAlign: TextAlign.center,
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                     style: TextStyles.font19Regular(
//                                       context: context,
//                                     ),
//                                   ),
//                                   SizedBox(height: 8.h),
//                                   SharedButton(
//                                     text: "Add to offer",
//                                     func:
//                                         selectedSpecifics.length !=
//                                             product
//                                                 .productEntity
//                                                 .productSpecifies
//                                                 .length
//                                         ? null
//                                         : () {
//                                             final List<
//                                               OfferProductWithRealProductsValues
//                                             >
//                                             selectedProductsTemp =
//                                                 List<
//                                                   OfferProductWithRealProductsValues
//                                                 >.from(state.selectedProducts);

//                                             final int
//                                             index = selectedProductsTemp.indexWhere(
//                                               (selectedProduct) =>
//                                                   selectedProduct
//                                                           .offerProduct
//                                                           .productId ==
//                                                       product
//                                                           .productEntity
//                                                           .productId &&
//                                                   const DeepCollectionEquality.unordered()
//                                                       .equals(
//                                                         selectedProduct
//                                                             .offerProduct
//                                                             .productSpecifies,
//                                                         selectedSpecifics,
//                                                       ) &&
//                                                   const DeepCollectionEquality.unordered()
//                                                       .equals(
//                                                         selectedProduct
//                                                             .offerProduct
//                                                             .productAdditions,
//                                                         selectedAdditions,
//                                                       ),
//                                             );

//                                             if (index == -1) {
//                                               selectedProductsTemp.add(
//                                                 OfferProductWithRealProductsValues(
//                                                   offerProduct: product
//                                                       .productEntity
//                                                       .copyWith(
//                                                         productSpecifies:
//                                                             selectedSpecifics,
//                                                         productAdditions:
//                                                             selectedAdditions,
//                                                       ),
//                                                   offerProductOfferPieces:
//                                                       counter,
//                                                 ),
//                                               );
//                                             } else {
//                                               final oldItem =
//                                                   selectedProductsTemp[index];

//                                               selectedProductsTemp[index] =
//                                                   oldItem.copyWith(
//                                                     offerProductOfferPieces:
//                                                         oldItem
//                                                             .offerProductOfferPieces +
//                                                         counter /*offerProduct: oldItem.offerProduct*/,
//                                                   );
//                                             }

//                                             emit(
//                                               state.copyWith(
//                                                 selectedProducts:
//                                                     selectedProductsTemp,
//                                               ),
//                                             );
//                                             Navigator.pop(context);
//                                           },
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         );
//       },
//     );
//   }

//   void setSelectedProductsAfterReturnFromSubmitOfferPage(
//     List<OfferProductWithRealProductsValues> selectedProducts,
//   ) => emit(
//     state.copyWith(
//       selectedProducts: List<OfferProductWithRealProductsValues>.from(
//         selectedProducts,
//       ),
//     ),
//   );
// }
