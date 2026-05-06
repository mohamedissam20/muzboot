import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/injection_container.dart' as di;

import '../../../../domain/entities/offer_entities/offer_address_headers_entity.dart';
import '../../../../domain/entities/offer_entities/product_address_headers_entity.dart';
import '../../../../domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import '../../../../../../router/routes.dart';
import '../../../../../../utils/color_manager.dart';
import '../../../../../../utils/text_styles.dart';
import '../../../../../../utils/app_constants.dart';
import '../../../../../../components/if_text_big_then_slide.dart';
import '../../../../../../components/shared_button.dart';
import '../../../../domain/entities/offer_entities/offer_with_real_products_values.dart';
import '../../../../../../text_form_fields/notes_or_description_text_field.dart';
import '../../../../../../utils/contains_arabic.dart';
import '../../../../../app_cubit/controller/app_cubit.dart';
import '../../../../../app_cubit/controller/app_states.dart';
import '../../../../domain/entities/review/reviews_entity.dart';
import '../../../widgets/image_arrows.dart';
import '../controller/select_offer_cubit.dart';
import '../controller/select_offer_states.dart';
import 'widgets/offer_specifies_and_additions_builder.dart';

mixin OfferBottomSheetMixin {
  void selectedOffer({
    required BuildContext pageContext,
    required OfferWithRealProductsValues offer,
  }) {
    if (AppConstants.offerDateInlineCondition(theOffer: offer) ==
        AppConstants.expiredText) {
      return;
    }
    showModalBottomSheet(
      enableDrag: false,
      useRootNavigator: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10.r),
          topRight: Radius.circular(10.r),
        ),
      ),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      context: pageContext,
      isScrollControlled: true,
      builder: (BuildContext bottomSheetBuilderContext) {
        double theOldPrice = 0;
        for (OfferProductWithRealProductsValues offerProduct
            in offer.offerProducts) {
          theOldPrice +=
              (offerProduct.offerProduct.productPrice +
              offerProduct.offerProductOfferPieces);
        }

        return BlocProvider(
          create: (_) => di.sl<SelectOfferCubit>()..start(offer: offer),
          child: BlocListener<SelectOfferCubit, SelectOfferStates>(
            listener:
                (
                  BuildContext listenerContext,
                  SelectOfferStates listenerState,
                ) {
                  if (listenerState is FinishSubmittingOffer) {
                    Navigator.pop(bottomSheetBuilderContext);
                    if (listenerState.anyCartChanges == true) {
                      ScaffoldMessenger.of(pageContext).showSnackBar(
                        SnackBar(
                          backgroundColor: ColorManager.appMainColor(
                            context: listenerContext,
                          ),
                          content: Row(
                            children: [
                              Icon(
                                Icons.add_shopping_cart,
                                color: ColorManager.themeReverseColor(
                                  context: listenerContext,
                                ),
                                size: 20.r,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Successfully Added',
                                style:
                                    TextStyles.font20Regular(
                                      context: listenerContext,
                                    ).copyWith(
                                      color: ColorManager.themeReverseColor(
                                        context: listenerContext,
                                      ),
                                    ),
                              ),
                              Spacer(),
                              GestureDetector(
                                onTap: () {
                                  ScaffoldMessenger.of(
                                    pageContext,
                                  ).clearSnackBars();
                                },
                                child: Row(
                                  children: [
                                    Text(
                                      'Cart',
                                      style:
                                          TextStyles.font20Regular(
                                            context: listenerContext,
                                          ).copyWith(
                                            color:
                                                ColorManager.themeReverseColor(
                                                  context: listenerContext,
                                                ),
                                          ),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      color: ColorManager.themeReverseColor(
                                        context: listenerContext,
                                      ),
                                      size: 20.r,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                  }
                },
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(
                  bottomSheetBuilderContext,
                ).viewInsets.bottom,
              ),
              child: FractionallySizedBox(
                heightFactor: 0.8,
                child: Container(
                  color: ColorManager.backgroundColor(
                    context: bottomSheetBuilderContext,
                  ),
                  child: Stack(
                    children: [
                      SingleChildScrollView(
                        child: Column(
                          children: [
                            SizedBox(
                              height:
                                  MediaQuery.sizeOf(
                                    bottomSheetBuilderContext,
                                  ).height *
                                  0.8 *
                                  .6,
                              width:
                                  MediaQuery.sizeOf(
                                    bottomSheetBuilderContext,
                                  ).height *
                                  0.8 *
                                  .6,
                              child: Stack(
                                children: [
                                  Builder(
                                    builder: (BuildContext context) => PageView.builder(
                                      controller: SelectOfferCubit.get(
                                        context,
                                      ).pageController,
                                      onPageChanged: (pageIndex) {
                                        SelectOfferCubit.get(
                                          context,
                                        ).selectImage(pageIndex);
                                      },
                                      itemBuilder: (context, index) =>
                                          CachedNetworkImage(
                                            imageUrl: SelectOfferCubit.get(
                                              context,
                                            ).images[index],
                                            fit: BoxFit.cover,
                                            placeholder: (context, url) => Center(
                                              child: Platform.isIOS
                                                  ? CupertinoActivityIndicator()
                                                  : CircularProgressIndicator(),
                                            ),
                                            errorWidget:
                                                (context, url, error) => Center(
                                                  child: Icon(
                                                    Icons.broken_image,
                                                    size: 25.r,
                                                    color: ColorManager.grey(
                                                      context:
                                                          bottomSheetBuilderContext,
                                                    ),
                                                  ),
                                                ),
                                          ),
                                      itemCount: SelectOfferCubit.get(
                                        context,
                                      ).images.length,
                                    ),
                                  ),
                                  Builder(
                                    builder: (BuildContext context) {
                                      if (SelectOfferCubit.get(
                                            context,
                                          ).images.length >
                                          1) {
                                        return ProductImageNavigator(
                                          controller: SelectOfferCubit.get(
                                            context,
                                          ).pageController,
                                          totalImages: SelectOfferCubit.get(
                                            context,
                                          ).images.length,
                                          onImageSelected: SelectOfferCubit.get(
                                            context,
                                          ).selectImage,
                                        );
                                      } else {
                                        return SizedBox.shrink();
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(10.0.r),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  IfTextBigThenSlide(
                                    text: offer.offerName,
                                    textStyle: TextStyles.font25Bold(
                                      context: bottomSheetBuilderContext,
                                    ),
                                    ifTextIsNotBig:
                                        TextPositionIfNotSliding.notCenter,
                                  ),
                                  SizedBox(height: 8.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          offer.offerDescription ??
                                              "No Description",
                                          maxLines: 200,
                                          overflow: TextOverflow.ellipsis,
                                          textDirection:
                                              containsArabic(
                                                offer.offerDescription ??
                                                    "No Description",
                                              )
                                              ? TextDirection.rtl
                                              : TextDirection.ltr,
                                          style:
                                              TextStyles.font19Regular(
                                                context:
                                                    bottomSheetBuilderContext,
                                              ).copyWith(
                                                color: ColorManager.grey(
                                                  context:
                                                      bottomSheetBuilderContext,
                                                ),
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Padding(
                                    padding: EdgeInsetsDirectional.only(
                                      top: 8.0.h,
                                    ),
                                    child: Text(
                                      "Offer products (${offer.offerProducts.length}) : ",
                                      style:
                                          TextStyles.font20Regular(
                                            context: bottomSheetBuilderContext,
                                          ).copyWith(
                                            color:
                                                ColorManager.themeReverseColor(
                                                  context:
                                                      bottomSheetBuilderContext,
                                                ),
                                          ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: 40.r + 16.r,
                                    child: ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      physics: const BouncingScrollPhysics(),
                                      itemCount: offer.offerProducts.length,
                                      separatorBuilder: (_, __) =>
                                          SizedBox(width: 12.r),
                                      itemBuilder: (_, index) {
                                        return Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            SizedBox(
                                              height: 40.r,
                                              child:
                                                  BlocSelector<
                                                    SelectOfferCubit,
                                                    SelectOfferStates,
                                                    ({
                                                      int?
                                                      opedSpecificsAndAdditions,
                                                      bool startLoading,
                                                      bool
                                                      isCheckedProductsContainsProductName,
                                                    })
                                                  >(
                                                    selector: (state) => (
                                                      opedSpecificsAndAdditions:
                                                          state
                                                              .openedSpecificsAndAdditions,
                                                      startLoading:
                                                          state.startLoading,
                                                      isCheckedProductsContainsProductName: state
                                                          .checkedProducts
                                                          .contains(
                                                            offer
                                                                .offerProducts[index]
                                                                .offerProduct
                                                                .productName,
                                                          ),
                                                    ),
                                                    builder:
                                                        (
                                                          context,
                                                          ({
                                                            int?
                                                            opedSpecificsAndAdditions,
                                                            bool startLoading,
                                                            bool
                                                            isCheckedProductsContainsProductName,
                                                          })
                                                          offerProductsModel,
                                                        ) {
                                                          final bool
                                                          isProductHasNoSpecifiesOrAdditions =
                                                              offer
                                                                  .offerProducts[index]
                                                                  .offerProduct
                                                                  .productSpecifies
                                                                  .isEmpty &&
                                                              offer
                                                                  .offerProducts[index]
                                                                  .offerProduct
                                                                  .productAdditions
                                                                  .isEmpty;
                                                          final bool
                                                          isProductOpen =
                                                              offerProductsModel
                                                                  .opedSpecificsAndAdditions ==
                                                              index;

                                                          return GestureDetector(
                                                            onTap:
                                                                offerProductsModel
                                                                        .startLoading ||
                                                                    isProductHasNoSpecifiesOrAdditions
                                                                ? null
                                                                : () {
                                                                    SelectOfferCubit.get(
                                                                      context,
                                                                    ).handleOpedSpecificsAndAdditions(
                                                                      index,
                                                                    );
                                                                  },
                                                            child: AnimatedContainer(
                                                              duration:
                                                                  const Duration(
                                                                    milliseconds:
                                                                        250,
                                                                  ),
                                                              padding:
                                                                  EdgeInsets.symmetric(
                                                                    horizontal:
                                                                        12.r,
                                                                    vertical:
                                                                        8.r,
                                                                  ),
                                                              decoration: BoxDecoration(
                                                                color:
                                                                    isProductOpen
                                                                    ? (ColorManager.appMainColorReverse(
                                                                        context:
                                                                            bottomSheetBuilderContext,
                                                                      ))
                                                                    : ColorManager.appMainColor(
                                                                        context:
                                                                            bottomSheetBuilderContext,
                                                                      ),
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      12.r,
                                                                    ),
                                                                boxShadow: [
                                                                  BoxShadow(
                                                                    color: Colors
                                                                        .black
                                                                        .withValues(
                                                                          alpha:
                                                                              0.15,
                                                                        ),
                                                                    blurRadius:
                                                                        6,
                                                                    offset:
                                                                        const Offset(
                                                                          0,
                                                                          3,
                                                                        ),
                                                                  ),
                                                                ],
                                                              ),
                                                              child: Row(
                                                                children: [
                                                                  Text(
                                                                    "${offer.offerProducts[index].offerProductOfferPieces}x ${offer.offerProducts[index].offerProduct.productName}",
                                                                    style:
                                                                        TextStyles.font16SemiBold(
                                                                          context:
                                                                              bottomSheetBuilderContext,
                                                                        ).copyWith(
                                                                          color:
                                                                              isProductOpen
                                                                              ? ColorManager.themeSameColor(
                                                                                  context: bottomSheetBuilderContext,
                                                                                )
                                                                              : ColorManager.themeReverseColor(
                                                                                  context: bottomSheetBuilderContext,
                                                                                ),
                                                                        ),
                                                                  ),
                                                                  if (offerProductsModel
                                                                      .isCheckedProductsContainsProductName)
                                                                    Padding(
                                                                      padding: const EdgeInsets.only(
                                                                        left:
                                                                            6.0,
                                                                      ),
                                                                      child: Icon(
                                                                        Icons
                                                                            .verified_rounded,
                                                                        size: 18
                                                                            .r,
                                                                        color:
                                                                            isProductOpen
                                                                            ? ColorManager.themeSameColor(
                                                                                context: bottomSheetBuilderContext,
                                                                              )
                                                                            : ColorManager.appMainColorReverse(
                                                                                context: bottomSheetBuilderContext,
                                                                              ),
                                                                      ),
                                                                    ),
                                                                ],
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                  ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.all(8.0.r),
                                    child:
                                        BlocSelector<
                                          SelectOfferCubit,
                                          SelectOfferStates,
                                          int?
                                        >(
                                          selector: (SelectOfferStates state) =>
                                              state.openedSpecificsAndAdditions,
                                          builder: (context, openedIndex) {
                                            if (openedIndex == null) {
                                              return SizedBox.shrink();
                                            }
                                            return OfferProductDetails(
                                              offer: offer,
                                              openedIndex: openedIndex,
                                            );
                                          },
                                        ),
                                  ),
                                  // BlocSelector<SelectOfferCubit,SelectOfferStates,SelectedOfferProductSpecifiesAndAdditionsModel>(
                                  //   selector: (SelectOfferStates state)=> SelectedOfferProductSpecifiesAndAdditionsModel(
                                  //     selectedOfferProductSelectedAdditions: state.selectedAdditions,
                                  //     selectedOfferProductSelectedSpecifies: state.selectedSpecifies,
                                  //     openedSpecificsAndAdditions: state.openedSpecificsAndAdditions,
                                  //     startLoading: state.startLoading,
                                  //   ),
                                  //   builder: (BuildContext offerProductSpAndAdBuilderContext,SelectedOfferProductSpecifiesAndAdditionsModel selectedOfferProductSpecifiesAndAdditionsModel){
                                  //     // selectedSpecifies = {
                                  //     //   "productOneName" : {
                                  //     //     "specify1" : {
                                  //     //       offerPiece1 : "option",
                                  //     //       offerPiece2 : "option",
                                  //     //     },
                                  //     //     "specify1" : {
                                  //     //       offerPiece1 : "option",
                                  //     //       offerPiece2 : "option",
                                  //     //     }
                                  //     //   },
                                  //     //   "productTwoName" : {
                                  //     //     "specify1" : {
                                  //     //       offerPiece1 : "option",
                                  //     //       offerPiece2 : "option",
                                  //     //     },
                                  //     //     "specify1" : {
                                  //     //       offerPiece1 : "option",
                                  //     //       offerPiece2 : "option",
                                  //     //     }
                                  //     //   }
                                  //     // }
                                  //     final bool isThereAnySelectedProductAndThisProductHasSpecifiesOrAdditions = selectedOfferProductSpecifiesAndAdditionsModel.openedSpecificsAndAdditions != null && (offer.offerProducts![selectedOfferProductSpecifiesAndAdditionsModel.openedSpecificsAndAdditions!].offerProduct!.productSpecifies!.isNotEmpty || offer.offerProducts![selectedOfferProductSpecifiesAndAdditionsModel.openedSpecificsAndAdditions!].offerProduct!.productAdditions!.isNotEmpty);
                                  //
                                  //     return ConditionalBuilder(
                                  //       condition: isThereAnySelectedProductAndThisProductHasSpecifiesOrAdditions,
                                  //       builder: (_){
                                  //         final OfferProduct selectedOfferProduct = offer.offerProducts![selectedOfferProductSpecifiesAndAdditionsModel.openedSpecificsAndAdditions!];
                                  //         final int selectedOfferProductOfferPiece = selectedOfferProduct.offerProductOfferPieces!;
                                  //         return Padding(
                                  //           padding: EdgeInsetsDirectional.only(bottom: 8.h),
                                  //           child: Container(
                                  //               decoration: BoxDecoration(
                                  //                 border: Border.all(color: isDarkTheme ? Colors.white : Colors.black , width: 1),
                                  //               ),
                                  //               padding: EdgeInsetsDirectional.all(8.r),
                                  //               child: ListView.separated(
                                  //                 shrinkWrap: true,
                                  //                 physics: NeverScrollableScrollPhysics(),
                                  //                 itemBuilder: (_,productNumberOfPieces){
                                  //                   final bool ifSelectedOfferProductSpecifiesNotEmpty = selectedOfferProduct.offerProduct!.productSpecifies!.isNotEmpty;
                                  //                   return Row(
                                  //                     children: [
                                  //                       if(selectedOfferProductOfferPiece > 1)
                                  //                         Column(
                                  //                           mainAxisAlignment: MainAxisAlignment.center,
                                  //                           children: [
                                  //                             Text("(${productNumberOfPieces+1})",style:Theme.of(offerProductSpAndAdBuilderContext).textTheme.bodyMedium!.copyWith(color: isDarkTheme ? Colors.white : Colors.black ,fontWeight: FontWeight.normal, fontSize: 20.r)),
                                  //                           ],
                                  //                         ),
                                  //                       if(selectedOfferProductOfferPiece > 1)
                                  //                         SizedBox(width: 20.w,),
                                  //                       Expanded(
                                  //                         child: Column(
                                  //                           children: [
                                  //                             if(ifSelectedOfferProductSpecifiesNotEmpty)
                                  //                               ListView.separated(
                                  //                                 shrinkWrap: true,
                                  //                                 physics: NeverScrollableScrollPhysics(),
                                  //                                 itemBuilder: (_, specifyIndex){
                                  //                                   // selectedSpecifies = {
                                  //                                   //   "productOneName" : {
                                  //                                   //     "specify1" : {
                                  //                                   //       offerPiece1 : "option",
                                  //                                   //       offerPiece2 : "option",
                                  //                                   //     },
                                  //                                   //     "specify1" : {
                                  //                                   //       offerPiece1 : "option",
                                  //                                   //       offerPiece2 : "option",
                                  //                                   //     }
                                  //                                   //   },
                                  //                                   //   "productTwoName" : {
                                  //                                   //     "specify1" : {
                                  //                                   //       offerPiece1 : "option",
                                  //                                   //       offerPiece2 : "option",
                                  //                                   //     },
                                  //                                   //     "specify1" : {
                                  //                                   //       offerPiece1 : "option",
                                  //                                   //       offerPiece2 : "option",
                                  //                                   //     }
                                  //                                   //   }
                                  //                                   // }
                                  //                                   final bool ifSpecifyContainArabic = containsArabic(selectedOfferProduct.offerProduct!.productSpecifies!.keys.toList()[specifyIndex]);
                                  //                                   final String specify = selectedOfferProduct.offerProduct!.productSpecifies!.keys.toList()[specifyIndex];
                                  //                                   return Column(
                                  //                                     crossAxisAlignment: ifSpecifyContainArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                  //                                     children: [
                                  //                                       ifTextBigThenSlide(text: "$specify : ", textSize: 19, isBold: false, isCustomizedColor: false, isCustomizedTheme: false,ifTextIsNotBig: TextPositionIfNotSliding.notCenter,),
                                  //                                       SizedBox(height: 5.r),
                                  //                                       Wrap(
                                  //                                         spacing: 10.r,
                                  //                                         runSpacing: 10.r,
                                  //                                         children: List.generate(
                                  //                                             selectedOfferProduct.offerProduct!.productSpecifies![
                                  //                                             specify
                                  //                                             ].length,
                                  //                                                 (optionIndex) {
                                  //                                               // selectedSpecifies = {
                                  //                                               //   "productOneName" : {
                                  //                                               //     "specify1" : {
                                  //                                               //       offerPiece1 : "option",
                                  //                                               //       offerPiece2 : "option",
                                  //                                               //     },
                                  //                                               //     "specify1" : {
                                  //                                               //       offerPiece1 : "option",
                                  //                                               //       offerPiece2 : "option",
                                  //                                               //     }
                                  //                                               //   },
                                  //                                               //   "productTwoName" : {
                                  //                                               //     "specify1" : {
                                  //                                               //       offerPiece1 : "option",
                                  //                                               //       offerPiece2 : "option",
                                  //                                               //     },
                                  //                                               //     "specify1" : {
                                  //                                               //       offerPiece1 : "option",
                                  //                                               //       offerPiece2 : "option",
                                  //                                               //     }
                                  //                                               //   }
                                  //                                               // }
                                  //                                               Color getColor() {
                                  //                                                 final Color normal = isDarkTheme ? darkItemColor : lightItemColor;
                                  //                                                 final Color selectedColor = isDarkTheme ? Colors.grey[700]! : Colors.grey[400]!;
                                  //
                                  //                                                 final bool isSelectedSpecifiesEmpty = selectedOfferProductSpecifiesAndAdditionsModel.selectedOfferProductSelectedSpecifies.isNotEmpty;
                                  //                                                 if(isSelectedSpecifiesEmpty)
                                  //                                                 {
                                  //                                                   bool isSelectedProductFoundInSelectedSpecifics = selectedOfferProductSpecifiesAndAdditionsModel.selectedOfferProductSelectedSpecifies.keys.toList().contains(selectedOfferProduct.offerProduct!.productName);
                                  //                                                   if(isSelectedProductFoundInSelectedSpecifics)
                                  //                                                   {
                                  //                                                     final bool ifSelectedSpecificFountInSelectedProductSelectedSpecifiesMap = selectedOfferProductSpecifiesAndAdditionsModel.selectedOfferProductSelectedSpecifies[selectedOfferProduct.offerProduct!.productName]!.keys.toList().contains(selectedOfferProduct.offerProduct!.productSpecifies!.keys.toList()[specifyIndex]);
                                  //                                                     if(ifSelectedSpecificFountInSelectedProductSelectedSpecifiesMap)
                                  //                                                     {
                                  //                                                       final bool ifThisOptionIsInThisSpecifyOptions = selectedOfferProductSpecifiesAndAdditionsModel.selectedOfferProductSelectedSpecifies[selectedOfferProduct.offerProduct!.productName]![selectedOfferProduct.offerProduct!.productSpecifies!.keys.toList()[specifyIndex]]!.keys.toList().contains("$productNumberOfPieces");
                                  //                                                       if(ifThisOptionIsInThisSpecifyOptions)
                                  //                                                       {
                                  //                                                         final bool ifThisOptionIsSelectedOption = selectedOfferProductSpecifiesAndAdditionsModel.selectedOfferProductSelectedSpecifies[selectedOfferProduct.offerProduct!.productName]![selectedOfferProduct.offerProduct!.productSpecifies!.keys.toList()[specifyIndex]]!["$productNumberOfPieces"] == selectedOfferProduct.offerProduct!.productSpecifies![selectedOfferProduct.offerProduct!.productSpecifies!.keys.toList()[specifyIndex]][optionIndex];
                                  //                                                         if(ifThisOptionIsSelectedOption)
                                  //                                                         {
                                  //                                                           return selectedColor;
                                  //                                                         }
                                  //                                                         else
                                  //                                                         {
                                  //                                                           return normal;
                                  //                                                         }
                                  //                                                       }
                                  //                                                       else
                                  //                                                       {
                                  //                                                         return normal;
                                  //                                                       }
                                  //                                                     }
                                  //                                                     else
                                  //                                                     {
                                  //                                                       return normal;
                                  //                                                     }
                                  //                                                   }
                                  //                                                   else
                                  //                                                   {
                                  //                                                     return normal;
                                  //                                                   }
                                  //                                                 }
                                  //                                                 else
                                  //                                                 {
                                  //                                                   return normal;
                                  //                                                 }
                                  //                                               }
                                  //
                                  //                                               return GestureDetector(
                                  //                                                 onTap: selectedOfferProductSpecifiesAndAdditionsModel.startLoading ? null : () {
                                  //                                                   SelectOfferCubit.get(offerProductSpAndAdBuilderContext).selectSpecificOption(
                                  //                                                     selectedOfferProduct: selectedOfferProduct,
                                  //                                                     productNumberOfPieces: productNumberOfPieces,
                                  //                                                     specifyIndex: specifyIndex,
                                  //                                                     optionIndex: optionIndex,
                                  //                                                   );
                                  //                                                 },
                                  //                                                 child: IntrinsicWidth(
                                  //                                                   child: Container(
                                  //                                                     padding: EdgeInsetsDirectional.all(10.r),
                                  //                                                     decoration: BoxDecoration(
                                  //                                                       color: getColor(),
                                  //                                                       borderRadius: BorderRadius.circular(8.r),
                                  //                                                     ),
                                  //                                                     clipBehavior: Clip.antiAliasWithSaveLayer,
                                  //                                                     child: Center(
                                  //                                                       child: Text(
                                  //                                                         selectedOfferProduct.offerProduct!.productSpecifies![
                                  //                                                         selectedOfferProduct.offerProduct!.productSpecifies!
                                  //                                                             .keys
                                  //                                                             .toList()[specifyIndex]][optionIndex],
                                  //                                                         textAlign: TextAlign.center,
                                  //                                                         style: Theme.of(offerProductSpAndAdBuilderContext)
                                  //                                                             .textTheme
                                  //                                                             .bodyMedium!
                                  //                                                             .copyWith(fontSize: 19.r),
                                  //                                                       ),
                                  //                                                     ),
                                  //                                                   ),
                                  //                                                 ),
                                  //                                               );
                                  //                                             }),
                                  //                                       ),
                                  //                                     ],
                                  //                                   );
                                  //                                 },
                                  //                                 separatorBuilder: (_, __) => SizedBox(height: 10.h),
                                  //                                 itemCount: selectedOfferProduct.offerProduct!.productSpecifies!.length,
                                  //                               ),
                                  //                             if(selectedOfferProduct.offerProduct!.productAdditions!.isNotEmpty)
                                  //                               SizedBox(height: 20.h,),
                                  //                             if(selectedOfferProduct.offerProduct!.productAdditions!.isNotEmpty)
                                  //                               Text("Additions",style:Theme.of(offerProductSpAndAdBuilderContext).textTheme.bodyMedium!.copyWith(color: isDarkTheme ? Colors.white : Colors.black ,fontWeight: FontWeight.normal, fontSize: 20.r)),
                                  //                             if(selectedOfferProduct.offerProduct!.productAdditions!.isNotEmpty)
                                  //                               SizedBox(height: 10.h,),
                                  //                             if(selectedOfferProduct.offerProduct!.productAdditions!.isNotEmpty)
                                  //                               Wrap(
                                  //                                 spacing: 10.w,
                                  //                                 runSpacing: 10.h,
                                  //                                 children: List.generate(
                                  //                                   selectedOfferProduct.offerProduct!.productAdditions!.length, (additionIndex) {
                                  //                                   // additions = {
                                  //                                   //   'product1' :{
                                  //                                   //     '0' : {
                                  //                                   //       "addition1" : 10,
                                  //                                   //     },
                                  //                                   //   },
                                  //                                   //   'product2' :{
                                  //                                   //     '0' : {
                                  //                                   //       "addition1" : 2,
                                  //                                   //       "addition2" : 50,
                                  //                                   //     },
                                  //                                   //   }
                                  //                                   // };
                                  //                                   Color getColor() {
                                  //                                     final Color normal = isDarkTheme ? darkItemColor : lightItemColor;
                                  //                                     final Color selectedColor = isDarkTheme ? Colors.grey[700]! : Colors.grey[400]!;
                                  //
                                  //                                     final bool ifSelectedAdditionsNotEmpty = selectedOfferProductSpecifiesAndAdditionsModel.selectedOfferProductSelectedAdditions.isNotEmpty;
                                  //                                     if(ifSelectedAdditionsNotEmpty)
                                  //                                     {
                                  //                                       final bool ifThisOfferProductIsInSelectedAdditions = selectedOfferProductSpecifiesAndAdditionsModel.selectedOfferProductSelectedAdditions.keys.toList().contains(selectedOfferProduct.offerProduct!.productName);
                                  //                                       if(ifThisOfferProductIsInSelectedAdditions)
                                  //                                       {
                                  //                                         final bool ifThisSelectedOfferProductMapContainsThisOfferPieceIndex = selectedOfferProductSpecifiesAndAdditionsModel.selectedOfferProductSelectedAdditions[selectedOfferProduct.offerProduct!.productName]!.keys.toList().contains("$productNumberOfPieces");
                                  //                                         if(ifThisSelectedOfferProductMapContainsThisOfferPieceIndex)
                                  //                                         {
                                  //                                           final bool ifThisOptionIsSelected = selectedOfferProductSpecifiesAndAdditionsModel.selectedOfferProductSelectedAdditions[selectedOfferProduct.offerProduct!.productName]!["$productNumberOfPieces"]!.keys.toList().contains(selectedOfferProduct.offerProduct!.productAdditions!.keys.toList()[additionIndex]);
                                  //                                           if(ifThisOptionIsSelected)
                                  //                                           {
                                  //                                             return selectedColor;
                                  //                                           }
                                  //                                           else
                                  //                                           {
                                  //                                             return normal;
                                  //                                           }
                                  //                                         }
                                  //                                         else
                                  //                                         {
                                  //                                           return normal;
                                  //                                         }
                                  //                                       }
                                  //                                       else
                                  //                                       {
                                  //                                         return normal;
                                  //                                       }
                                  //                                     }
                                  //                                     else
                                  //                                     {
                                  //                                       return normal;
                                  //                                     }
                                  //                                   }
                                  //
                                  //                                   return GestureDetector(
                                  //                                     onTap: selectedOfferProductSpecifiesAndAdditionsModel.startLoading ? null : () {
                                  //                                       SelectOfferCubit.get(offerProductSpAndAdBuilderContext).selectOrDeselectAddition(
                                  //                                         selectedOfferProduct: selectedOfferProduct,
                                  //                                         productNumberOfPieces: productNumberOfPieces,
                                  //                                         additionIndex: additionIndex,
                                  //                                         offer: offer,
                                  //                                       );
                                  //                                     },
                                  //                                     child: IntrinsicWidth(
                                  //                                       child: Container(
                                  //                                         padding: EdgeInsetsDirectional.all(10.r),
                                  //                                         decoration: BoxDecoration(
                                  //                                           color: getColor(),
                                  //                                           borderRadius: BorderRadius.circular(8.r),
                                  //                                         ),
                                  //                                         clipBehavior: Clip.antiAliasWithSaveLayer,
                                  //                                         child: Center(
                                  //                                           child: Text(
                                  //                                             "${
                                  //                                                 selectedOfferProduct.offerProduct!.productAdditions!.keys.toList()[additionIndex]
                                  //                                             }\n${
                                  //                                                 selectedOfferProduct.offerProduct!.productAdditions![selectedOfferProduct.offerProduct!.productAdditions!.keys.toList()[additionIndex]]
                                  //                                             }${offer.offerCurrency}",
                                  //                                             textAlign: TextAlign.center,
                                  //                                             style: Theme.of(offerProductSpAndAdBuilderContext)
                                  //                                                 .textTheme
                                  //                                                 .bodyMedium!
                                  //                                                 .copyWith(fontSize: 19.r),
                                  //                                           ),
                                  //                                         ),
                                  //                                       ),
                                  //                                     ),
                                  //                                   );
                                  //                                 },
                                  //                                 ),
                                  //                               ),
                                  //                           ],
                                  //                         ),
                                  //                       ),
                                  //                     ],
                                  //                   );
                                  //                 },
                                  //                 separatorBuilder: (context,index)=> Padding(
                                  //                   padding: EdgeInsetsDirectional.symmetric(vertical: 12.h),
                                  //                   child: Container(width: double.infinity,height: 2,color: Colors.black,),
                                  //                 ),
                                  //                 itemCount: selectedOfferProductOfferPiece,
                                  //               )
                                  //           ),
                                  //         );
                                  //       },
                                  //       fallback: (_)=> SizedBox.shrink(),
                                  //     );
                                  //   },
                                  // ),
                                  SizedBox(height: 8.r),
                                  BlocSelector<
                                    SelectOfferCubit,
                                    SelectOfferStates,
                                    ({int counter, bool startLoading})
                                  >(
                                    selector: (state) => (
                                      counter: state.counter,
                                      startLoading: state.startLoading,
                                    ),
                                    builder:
                                        (
                                          context,
                                          ({int counter, bool startLoading})
                                          counterModel,
                                        ) {
                                          bool canDecrease =
                                              counterModel.counter > 1 &&
                                              !counterModel.startLoading;
                                          bool canIncrease =
                                              (offer.offerMaxPieces! == 0 ||
                                                  counterModel.counter <
                                                      offer.offerMaxPieces!) &&
                                              !counterModel.startLoading;

                                          return Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 10.r,
                                              vertical: 8.r,
                                            ),
                                            decoration: BoxDecoration(
                                              color: ColorManager.appMainColor(
                                                context:
                                                    bottomSheetBuilderContext,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(30.r),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.05),
                                                  blurRadius: 6.r,
                                                  offset: Offset(0, 3.r),
                                                ),
                                              ],
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                GestureDetector(
                                                  onTap: canDecrease
                                                      ? () =>
                                                            SelectOfferCubit.get(
                                                              context,
                                                            ).decreaseCounter(
                                                              offer,
                                                            )
                                                      : null,
                                                  child: AnimatedContainer(
                                                    duration: Duration(
                                                      milliseconds: 200,
                                                    ),
                                                    width: 36.r,
                                                    height: 36.r,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: canDecrease
                                                          ? ColorManager.appMainColorReverse(
                                                              context:
                                                                  bottomSheetBuilderContext,
                                                            )
                                                          : ColorManager.grey(
                                                              context:
                                                                  bottomSheetBuilderContext,
                                                            ),
                                                    ),
                                                    child: Icon(
                                                      Icons.remove,
                                                      color: canDecrease
                                                          ? ColorManager.themeSameColor(
                                                              context:
                                                                  bottomSheetBuilderContext,
                                                            )
                                                          : ColorManager.themeReverseColor(
                                                              context:
                                                                  bottomSheetBuilderContext,
                                                            ),
                                                      size: 22.r,
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(width: 10.r),
                                                Text(
                                                  '${counterModel.counter}',
                                                  style: TextStyles.font22SemiBold(
                                                    context:
                                                        bottomSheetBuilderContext,
                                                  ),
                                                ),
                                                SizedBox(width: 10.r),
                                                GestureDetector(
                                                  onTap: canIncrease
                                                      ? () =>
                                                            SelectOfferCubit.get(
                                                              context,
                                                            ).increaseCounter(
                                                              offer,
                                                            )
                                                      : null,
                                                  child: AnimatedContainer(
                                                    duration: Duration(
                                                      milliseconds: 200,
                                                    ),
                                                    width: 36.r,
                                                    height: 36.r,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: canIncrease
                                                          ? ColorManager.appMainColorReverse(
                                                              context:
                                                                  bottomSheetBuilderContext,
                                                            )
                                                          : ColorManager.grey(
                                                              context:
                                                                  bottomSheetBuilderContext,
                                                            ),
                                                    ),
                                                    child: Icon(
                                                      Icons.add,
                                                      color: canIncrease
                                                          ? ColorManager.themeSameColor(
                                                              context:
                                                                  bottomSheetBuilderContext,
                                                            )
                                                          : ColorManager.themeReverseColor(
                                                              context:
                                                                  bottomSheetBuilderContext,
                                                            ),
                                                      size: 22.r,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                  ),
                                  SizedBox(height: 8.h),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 8.h,
                                      horizontal: 12.w,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ColorManager.appMainColor(
                                        context: bottomSheetBuilderContext,
                                      ),
                                      borderRadius: BorderRadius.circular(12.r),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 4,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            BlocSelector<
                                              SelectOfferCubit,
                                              SelectOfferStates,
                                              double
                                            >(
                                              selector: (state) =>
                                                  state.oldPrice,
                                              builder: (BuildContext con, oldPrice) => Text(
                                                "${oldPrice.toStringAsFixed(1)} EGP",
                                                style:
                                                    TextStyles.font14SemiBold(
                                                      context:
                                                          bottomSheetBuilderContext,
                                                    ).copyWith(
                                                      color: ColorManager.grey(
                                                        context:
                                                            bottomSheetBuilderContext,
                                                      ),
                                                      decoration: TextDecoration
                                                          .lineThrough,
                                                      decorationColor:
                                                          Colors.red,
                                                      decorationThickness: 2,
                                                    ),
                                              ),
                                            ),
                                            BlocSelector<
                                              SelectOfferCubit,
                                              SelectOfferStates,
                                              double
                                            >(
                                              selector: (state) =>
                                                  state.newPrice,
                                              builder:
                                                  (
                                                    BuildContext con,
                                                    newPrice,
                                                  ) => Text(
                                                    "${newPrice.toStringAsFixed(1)} EGP",
                                                    style: Theme.of(con)
                                                        .textTheme
                                                        .bodyMedium!
                                                        .copyWith(
                                                          fontSize: 20.r,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                  ),
                                            ),
                                          ],
                                        ),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 4.h,
                                            horizontal: 8.w,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.redAccent,
                                            borderRadius: BorderRadius.circular(
                                              8.r,
                                            ),
                                          ),
                                          child: Text(
                                            "-${((theOldPrice - offer.offerNewPrice) / theOldPrice * 100).toStringAsFixed(1)}%",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14.r,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 8.h,
                                      horizontal: 12.w,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ColorManager.appMainColor(
                                        context: bottomSheetBuilderContext,
                                      ),
                                      borderRadius: BorderRadius.circular(12.r),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 4,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: ConditionalBuilder(
                                      condition:
                                          AppConstants.offerDateInlineCondition(
                                                theOffer: offer,
                                              ) ==
                                              AppConstants.expiredText ||
                                          AppConstants.offerDateInlineCondition(
                                                theOffer: offer,
                                              ) ==
                                              AppConstants.untilStocksLastText,
                                      builder: (BuildContext context) => Text(
                                        AppConstants.offerDateInlineCondition(
                                          theOffer: offer,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            TextStyles.font21Bold(
                                              context:
                                                  bottomSheetBuilderContext,
                                            ).copyWith(
                                              color:
                                                  AppConstants.offerDateInlineCondition(
                                                        theOffer: offer,
                                                      ) ==
                                                      AppConstants.expiredText
                                                  ? ColorManager.grey(
                                                      context:
                                                          bottomSheetBuilderContext,
                                                    )
                                                  : ColorManager.themeReverseColor(
                                                      context:
                                                          bottomSheetBuilderContext,
                                                    ),
                                            ),
                                      ),
                                      fallback: (_) => StreamBuilder<int>(
                                        stream: Stream.periodic(
                                          const Duration(seconds: 1),
                                          (_) => 0,
                                        ),
                                        builder: (context, snapshot) {
                                          final remainingText =
                                              AppConstants.offerDateInlineCondition(
                                                theOffer: offer,
                                              );

                                          if (remainingText ==
                                              AppConstants.expiredText) {
                                            Navigator.pop(
                                              bottomSheetBuilderContext,
                                            );
                                            return const SizedBox.shrink();
                                          }

                                          String formattedTime = remainingText;

                                          try {
                                            if (remainingText.contains(":")) {
                                              final parts = remainingText
                                                  .split(":")
                                                  .map(int.parse)
                                                  .toList();
                                              final hours = parts[0];
                                              final minutes = parts[1];
                                              final seconds = parts[2];

                                              List<String> humanReadable = [];
                                              if (hours > 0) {
                                                humanReadable.add("${hours}h");
                                              }
                                              if (minutes > 0) {
                                                humanReadable.add(
                                                  "${minutes}m",
                                                );
                                              }
                                              humanReadable.add("${seconds}s");

                                              formattedTime = humanReadable
                                                  .join(" ");
                                            }
                                          } catch (_) {}

                                          return Text(
                                            formattedTime,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style:
                                                TextStyles.font21Bold(
                                                  context:
                                                      bottomSheetBuilderContext,
                                                ).copyWith(
                                                  color: ColorManager.themeReverseColor(
                                                    context:
                                                        bottomSheetBuilderContext,
                                                  ),
                                                ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    "Notes : ",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(bottomSheetBuilderContext)
                                        .textTheme
                                        .bodyMedium!
                                        .copyWith(fontSize: 19.r),
                                  ),
                                  SizedBox(height: 5.h),
                                  BlocSelector<
                                    SelectOfferCubit,
                                    SelectOfferStates,
                                    bool
                                  >(
                                    selector: (SelectOfferStates state) =>
                                        state.startLoading,
                                    builder:
                                        (
                                          BuildContext notesBuilderContext,
                                          bool startLoading,
                                        ) {
                                          return NotesOrDescriptionTextField(
                                            controller: SelectOfferCubit.get(
                                              notesBuilderContext,
                                            ).notesController,
                                            enable: !startLoading,
                                            label: "",
                                          );
                                        },
                                  ),
                                  SizedBox(height: 8.h),
                                  BlocSelector<
                                    SelectOfferCubit,
                                    SelectOfferStates,
                                    ({
                                      bool isReviewsLoading,
                                      bool isReviewsOpened,
                                      List<ReviewsEntity>? reviews,
                                      bool startLoading,
                                    })
                                  >(
                                    selector: (SelectOfferStates state) => (
                                      isReviewsOpened: state.isReviewsOpened,
                                      isReviewsLoading: state.isReviewsLoading,
                                      reviews: state.reviews,
                                      startLoading: state.startLoading,
                                    ),
                                    builder:
                                        (
                                          BuildContext reviewsBuilderContext,
                                          ({
                                            bool isReviewsLoading,
                                            bool isReviewsOpened,
                                            List<ReviewsEntity>? reviews,
                                            bool startLoading,
                                          })
                                          reviewsModel,
                                        ) {
                                          return Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  GestureDetector(
                                                    onTap:
                                                        reviewsModel
                                                                .isReviewsLoading ||
                                                            reviewsModel
                                                                .startLoading
                                                        ? null
                                                        : () async {
                                                            if (reviewsModel
                                                                .isReviewsOpened) {
                                                              SelectOfferCubit.get(
                                                                reviewsBuilderContext,
                                                              ).closeReviews();
                                                            } else {
                                                              if (reviewsModel
                                                                      .reviews ==
                                                                  null) {
                                                                SelectOfferCubit.get(
                                                                  reviewsBuilderContext,
                                                                ).getReviews(
                                                                  offer,
                                                                );
                                                              } else {
                                                                SelectOfferCubit.get(
                                                                  reviewsBuilderContext,
                                                                ).openReviews();
                                                              }
                                                            }
                                                          },
                                                    child: Row(
                                                      children: [
                                                        Text(
                                                          "Reviews",
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              Theme.of(
                                                                    reviewsBuilderContext,
                                                                  )
                                                                  .textTheme
                                                                  .bodyMedium!
                                                                  .copyWith(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    fontSize:
                                                                        26.r,
                                                                  ),
                                                        ),
                                                        SizedBox(width: 8),
                                                        AnimatedRotation(
                                                          turns:
                                                              reviewsModel
                                                                  .isReviewsOpened
                                                              ? 0.5
                                                              : 0,
                                                          duration:
                                                              const Duration(
                                                                milliseconds:
                                                                    200,
                                                              ),
                                                          child: Icon(
                                                            Icons
                                                                .keyboard_arrow_down_outlined,
                                                            color: ColorManager.themeReverseColor(
                                                              context:
                                                                  bottomSheetBuilderContext,
                                                            ),
                                                            size: 24.r,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Row(
                                                    children: [
                                                      ...List.generate(
                                                        offer.offerFullStars
                                                            .toInt(),
                                                        (_) => Icon(
                                                          Icons.star,
                                                          color: ColorManager.appMainColorReverse(
                                                            context:
                                                                bottomSheetBuilderContext,
                                                          ),
                                                          size: 20.r,
                                                        ),
                                                      ),
                                                      ...List.generate(
                                                        offer.offerHalfStars
                                                            .toInt(),
                                                        (_) => Icon(
                                                          Icons.star_half,
                                                          color: ColorManager.appMainColorReverse(
                                                            context:
                                                                bottomSheetBuilderContext,
                                                          ),
                                                          size: 20.r,
                                                        ),
                                                      ),
                                                      ...List.generate(
                                                        offer.offerEmptyStars
                                                            .toInt(),
                                                        (_) => Icon(
                                                          Icons.star_border,
                                                          color: ColorManager.appMainColorReverse(
                                                            context:
                                                                bottomSheetBuilderContext,
                                                          ),
                                                          size: 20.r,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 6.h),
                                              if (reviewsModel.isReviewsLoading)
                                                LinearProgressIndicator(),
                                              if (reviewsModel.isReviewsLoading)
                                                SizedBox(height: 6.h),
                                              ConditionalBuilder(
                                                condition: reviewsModel
                                                    .isReviewsOpened,
                                                builder: (_) => ConditionalBuilder(
                                                  condition: reviewsModel
                                                      .isReviewsLoading,
                                                  builder: (_) =>
                                                      const SizedBox.shrink(),
                                                  fallback: (_) => ConditionalBuilder(
                                                    condition: reviewsModel
                                                        .reviews!
                                                        .isNotEmpty,
                                                    builder: (_) => ListView.separated(
                                                      shrinkWrap: true,
                                                      physics:
                                                          const NeverScrollableScrollPhysics(),
                                                      itemBuilder: (_, index) => Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Container(
                                                            decoration: BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    15.r,
                                                                  ),
                                                              color: ColorManager.appMainColor(
                                                                context:
                                                                    bottomSheetBuilderContext,
                                                              ),
                                                            ),
                                                            clipBehavior: Clip
                                                                .antiAliasWithSaveLayer,
                                                            padding:
                                                                EdgeInsetsDirectional.all(
                                                                  8.r,
                                                                ),
                                                            child: Row(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                Column(
                                                                  children: [
                                                                    SizedBox(
                                                                      height:
                                                                          2.h,
                                                                    ),
                                                                    Container(
                                                                      width:
                                                                          35.r,
                                                                      height:
                                                                          35.r,
                                                                      decoration: BoxDecoration(
                                                                        shape: BoxShape
                                                                            .circle,
                                                                      ),
                                                                      clipBehavior:
                                                                          Clip.antiAliasWithSaveLayer,
                                                                      child: CachedNetworkImage(
                                                                        imageUrl:
                                                                            "${reviewsModel.reviews![index].reviewerImage}",
                                                                        fit: BoxFit
                                                                            .cover,
                                                                        placeholder:
                                                                            (
                                                                              context,
                                                                              url,
                                                                            ) => Center(
                                                                              child: Platform.isIOS
                                                                                  ? CupertinoActivityIndicator()
                                                                                  : CircularProgressIndicator(),
                                                                            ),
                                                                        errorWidget:
                                                                            (
                                                                              context,
                                                                              url,
                                                                              error,
                                                                            ) => Center(
                                                                              child: Icon(
                                                                                Icons.broken_image,
                                                                                size: 25.r,
                                                                                color: ColorManager.grey(
                                                                                  context: bottomSheetBuilderContext,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                                SizedBox(
                                                                  width: 10.w,
                                                                ),
                                                                Expanded(
                                                                  child: Column(
                                                                    crossAxisAlignment:
                                                                        containsArabic(
                                                                          reviewsModel
                                                                              .reviews![index]
                                                                              .reviewText,
                                                                        )
                                                                        ? CrossAxisAlignment
                                                                              .end
                                                                        : CrossAxisAlignment
                                                                              .start,
                                                                    children: [
                                                                      Row(
                                                                        children: [
                                                                          Expanded(
                                                                            child: Text(
                                                                              reviewsModel.reviews![index].reviewerName,
                                                                              maxLines: 1,
                                                                              overflow: TextOverflow.ellipsis,
                                                                              style: TextStyles.font20Regular(
                                                                                context: bottomSheetBuilderContext,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                      SizedBox(
                                                                        height:
                                                                            5.h,
                                                                      ),
                                                                      Text(
                                                                        reviewsModel
                                                                            .reviews![index]
                                                                            .reviewText,
                                                                        textDirection:
                                                                            containsArabic(
                                                                              reviewsModel.reviews![index].reviewText,
                                                                            )
                                                                            ? TextDirection.rtl
                                                                            : TextDirection.ltr,
                                                                        style: TextStyles.font21Regular(
                                                                          context:
                                                                              bottomSheetBuilderContext,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          Padding(
                                                            padding:
                                                                EdgeInsetsDirectional.only(
                                                                  start: 8.w,
                                                                  top: 1.h,
                                                                ),
                                                            child: Text(
                                                              '${reviewsModel.reviews![index].reviewDate}',
                                                              style:
                                                                  TextStyles.font14Regular(
                                                                    context:
                                                                        bottomSheetBuilderContext,
                                                                  ).copyWith(
                                                                    color: ColorManager.grey(
                                                                      context:
                                                                          bottomSheetBuilderContext,
                                                                    ),
                                                                  ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      separatorBuilder:
                                                          (_, __) => SizedBox(
                                                            height: 10.h,
                                                          ),
                                                      itemCount: reviewsModel
                                                          .reviews!
                                                          .length,
                                                    ),
                                                    fallback: (_) => Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Text(
                                                          "no reviews yet",
                                                          style:
                                                              TextStyles.font20Regular(
                                                                context:
                                                                    bottomSheetBuilderContext,
                                                              ).copyWith(
                                                                color: ColorManager.grey(
                                                                  context:
                                                                      bottomSheetBuilderContext,
                                                                ),
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                fallback: (_) =>
                                                    const SizedBox.shrink(),
                                              ),
                                            ],
                                          );
                                        },
                                  ),
                                  SizedBox(height: 6.h),
                                  BlocSelector<
                                    SelectOfferCubit,
                                    SelectOfferStates,
                                    ({
                                      int checkedProductsLength,
                                      bool startLoading,
                                    })
                                  >(
                                    selector: (SelectOfferStates state) => (
                                      checkedProductsLength:
                                          state.checkedProducts.length,
                                      startLoading: state.startLoading,
                                    ),
                                    builder:
                                        (
                                          BuildContext notesBuilderContext,
                                          ({
                                            int checkedProductsLength,
                                            bool startLoading,
                                          })
                                          addOfferButtonModel,
                                        ) {
                                          return ConditionalBuilder(
                                            condition: !addOfferButtonModel
                                                .startLoading,
                                            builder: (_) => SharedButton(
                                              text: "Add To Cart",
                                              func:
                                                  addOfferButtonModel
                                                          .checkedProductsLength <
                                                      offer.offerProducts.length
                                                  ? null
                                                  : AppConstants.user == null
                                                  ? () {
                                                      bottomSheetBuilderContext
                                                          .trackedPush(
                                                            Routes
                                                                .registerScreen,
                                                            extra: true,
                                                          );
                                                    }
                                                  : () {
                                                      SelectOfferCubit.get(
                                                        notesBuilderContext,
                                                      ).addButton(offer);
                                                    },
                                            ),
                                            fallback: (context) => Column(
                                              children: [
                                                SizedBox(
                                                  width: double.infinity,
                                                ),
                                                Platform.isIOS
                                                    ? CupertinoActivityIndicator()
                                                    : CircularProgressIndicator(),
                                              ],
                                            ),
                                          );
                                        },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          Padding(
                            padding: EdgeInsets.all(8.0.r),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.pop(bottomSheetBuilderContext);
                              },
                              child: Container(
                                height: 30.r,
                                width: 30.r,
                                decoration: BoxDecoration(
                                  color: ColorManager.themeReverseColor(
                                    context: bottomSheetBuilderContext,
                                  ),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 4.r,
                                      offset: Offset(0, 2.r),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.arrow_back,
                                  color: ColorManager.themeSameColor(
                                    context: bottomSheetBuilderContext,
                                  ),
                                  size: 20.r,
                                ),
                              ),
                            ),
                          ),
                          Spacer(),
                          Padding(
                            padding: EdgeInsets.all(8.0.r),
                            child: BlocSelector<AppCubit, AppStates, bool>(
                              selector: (state) => state.likes.any((item) {
                                if (item is ProductAddressHeadersEntity) {
                                  return item.productId == offer.offerId;
                                } else if (item is OfferAddressHeadersEntity) {
                                  return item.offerId == offer.offerId;
                                }
                                return false;
                              }),
                              builder: (_, isLiked) {
                                return GestureDetector(
                                  onTap: () {
                                    if (AppConstants.user == null) {
                                      bottomSheetBuilderContext.trackedPush(
                                        Routes.registerScreen,
                                        extra: true,
                                      );
                                      return;
                                    }
                                    if (isLiked) {
                                      AppConstants.appCubit.unlike(item: offer);
                                    } else {
                                      AppConstants.appCubit.like(item: offer);
                                    }
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(4.r),
                                    decoration: BoxDecoration(
                                      color: isLiked
                                          ? Colors.red
                                          : Colors.black45,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isLiked
                                          ? Icons.favorite
                                          : Icons.favorite_outline,
                                      color: Colors.white,
                                      size: 20.r,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
