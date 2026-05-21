import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_item_with_real_values.dart';

import '../../../../../../core/components/if_text_big_then_slide.dart';
import '../../../../../../core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import '../../../controller/cart_cubit.dart';
import '../../../controller/cart_states.dart';
import 'cart_offer_products_builder.dart';

class CartOfferBuilder extends StatelessWidget {
  final CartOfferWithRealProductValues cartOffer;
  const CartOfferBuilder({super.key, required this.cartOffer});

  @override
  Widget build(BuildContext navigateContext) {
    CartCubit cubit = navigateContext.read<CartCubit>();

    final double newPrice;

    final num offerPrice = cartOffer.offerWithRealProductsValues.offerNewPrice;
    final int offerQuantity = cartOffer.cartOfferEntity.itemQuantity;
    final double offerAdditionsTotalPrice = cartOffer
        .cartOfferEntity
        .offerProducts
        .fold(
          0.0,
          (sum, cartOfferProduct) =>
              sum +
              cartOfferProduct.productAdditions.values.fold(
                0.0,
                (sum2, additionsMap) =>
                    sum2 +
                    (additionsMap as Map).values.fold(
                      0.0,
                      (sum3, price) => sum3 + (price as num).toDouble(),
                    ),
              ),
        );

    newPrice = (offerPrice + offerAdditionsTotalPrice) * offerQuantity;

    double oldPrice = 0;

    for (OfferProductWithRealProductsValues offerProduct
        in cartOffer.offerWithRealProductsValues.offerProducts) {
      oldPrice +=
          (offerProduct.offerProduct.productPrice +
          offerProduct.offerProductOfferPieces);
    }

    oldPrice = (oldPrice + offerAdditionsTotalPrice) * offerQuantity;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: ColorManager.appMainColorReverse(context: navigateContext),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          width: 1,
          color: ColorManager.appMainColor(context: navigateContext),
        ),
      ),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: Banner(
        message:"-${((oldPrice - newPrice) / oldPrice * 100).toStringAsFixed(1)}%",
        location: BannerLocation.topStart,
        color: Colors.red,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.all(8.r),
              child: Row(
                children: [
                  Expanded(
                    child: IfTextBigThenSlide(
                      text: cartOffer.offerWithRealProductsValues.offerName,
                      textStyle: TextStyles.font18Bold(
                        context: navigateContext,
                      ),
                      ifTextIsNotBig: TextPositionIfNotSliding.notCenter,
                    ),
                  ),
                  SizedBox(width: 6.r),
                  SizedBox(
                    height: 30.r,
                    width: 30.r,
                    child: BlocSelector<CartCubit, CartStates, bool>(
                      selector: (CartStates state) =>
                          state.isDeletingItemsMap[cartOffer
                              .cartOfferEntity
                              .cartItemId] ??
                          false,
                      builder:
                          (
                            BuildContext isRemovingBuilderContext,
                            bool isRemoving,
                          ) {
                            return ConditionalBuilder(
                              condition: isRemoving,
                              builder: (_) => CircularProgressIndicator(),
                              fallback: (context) => GestureDetector(
                                onTap: () {
                                  cubit.removeItemFromCart(
                                    itemId:
                                        cartOffer.cartOfferEntity.cartItemId!,
                                  );
                                },
                                child: Container(
                                  padding: EdgeInsets.all(4.r),
                                  decoration: BoxDecoration(
                                    color: ColorManager.appMainColor(
                                      context: navigateContext,
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 10,
                                        offset: Offset(2, 3),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.delete,
                                    color: ColorManager.appMainColorReverse(
                                      context: navigateContext,
                                    ),
                                    size: 20.r,
                                  ),
                                ),
                              ),
                            );
                          },
                    ),
                  ),
                ],
              ),
            ),
            OfferProductsList(cartOffer: cartOffer),
            // Text("offer products : ",maxLines: 1,overflow: TextOverflow.ellipsis,style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontSize: 19.r)),
            // SizedBox(
            //     height: (28 * 10 ).r,
            //     child: ListView.separated(
            //       shrinkWrap: true,
            //       scrollDirection: Axis.horizontal,
            //       itemBuilder: (context,productIndex)=> Column(
            //         mainAxisAlignment: MainAxisAlignment.center,
            //         children: [
            //           Expanded(
            //             child: Container(
            //               width: 290.r,
            //               height: null,
            //               decoration: BoxDecoration(
            //                   color: isDarkTheme ? darkItemColor : lightItemColor ,
            //                   borderRadius: BorderRadius.circular(10.r),
            //                   border: Border.all(width: 1,color: ColorManager.appMainColor(context: navigateContext))
            //               ),
            //               clipBehavior: Clip.antiAliasWithSaveLayer,
            //               padding: EdgeInsets.all(8.0.r),
            //               child: Row(
            //                 crossAxisAlignment: CrossAxisAlignment.start,
            //                 children: [
            //                   Container(
            //                     height: 110.h,
            //                     width: 110.h,
            //                     decoration: BoxDecoration(
            //                         borderRadius: BorderRadius.circular(10.r),
            //                         // border: Border.all(width: 1,color: Colors.black)
            //                     ),
            //                     clipBehavior: Clip.antiAliasWithSaveLayer,
            //                     child: CachedNetworkImage(
            //                       //cacheKey: 'product_${cartOffer.cartItemId}_image_$index',
            //                       imageUrl: cartOffer.cartItemOfferProducts![productIndex].cartOfferProductImage!,
            //                       fit: BoxFit.cover,
            //                       placeholder: (context, url) => Center(
            //                         child: isIOS! ? CupertinoActivityIndicator() : CircularProgressIndicator(),
            //                       ),
            //                       errorWidget: (context, url, error) => Center(
            //                         child: Icon(
            //                           Icons.broken_image,
            //                           size: 25.r,
            //                           color: Colors.grey,
            //                         ),
            //                       ),
            //                     ),
            //                   ),
            //                   SizedBox(width: 10.r,),
            //                   Expanded(
            //                     child: SingleChildScrollView(
            //                       physics: BouncingScrollPhysics(),
            //                       child: Column(
            //                         crossAxisAlignment: CrossAxisAlignment.start,
            //                         children: [
            //                           Row(
            //                             children: [
            //                               Expanded(
            //                                 child: ifTextBigThenSlide(text: cartOffer.cartItemOfferProducts![productIndex].cartOfferProductName!, textSize: 20, isBold: true, isCustomizedColor: false, isCustomizedTheme: false,ifTextIsNotBig: TextPositionIfNotSliding.notCenter,),
            //                               ),
            //                               SizedBox(width: 3.r,),
            //                               Text("x${cartOffer.cartItemOfferProducts![productIndex].cartOfferProductOfferPeaces}",maxLines: 1,overflow: TextOverflow.ellipsis,style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold,fontSize: 20.r)),
            //                             ],
            //                           ),
            //                           SizedBox(height: 3.r,),
            //                           if(cartOffer.cartItemOfferProducts![productIndex].cartOfferProductSpecifics!.isNotEmpty || cartOffer.cartItemOfferProducts![productIndex].cartOfferProductAdditions!.isNotEmpty)
            //                             Column(
            //                               children: [
            //                                 ConditionalBuilder(
            //                                   condition: cartOffer.cartItemOfferProducts![productIndex].cartOfferProductOfferPeaces! > 1,
            //                                   builder: (_)=> ListView.separated(
            //                                     shrinkWrap: true,
            //                                     physics: NeverScrollableScrollPhysics(),
            //                                     itemBuilder: (context,offerProductOfferPieceIndex)=> ConditionalBuilder(
            //                                       condition: cartOffer.cartItemOfferProducts![productIndex].cartOfferProductAdditions!.keys.toList().contains("$offerProductOfferPieceIndex") || cartOffer.cartItemOfferProducts![productIndex].cartOfferProductSpecifics!.isNotEmpty,
            //                                       builder:(context)=> Container(
            //                                         decoration: BoxDecoration(
            //                                             border: Border.all(width: 1,color: ColorManager.appMainColor(context: navigateContext))
            //                                         ),
            //                                         padding: EdgeInsetsDirectional.all(8.r),
            //                                         child: Row(
            //                                           crossAxisAlignment: CrossAxisAlignment.center,
            //                                           children: [
            //                                             Text("(${offerProductOfferPieceIndex + 1})",maxLines: 1,overflow: TextOverflow.ellipsis,style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold,fontSize: 14.r)),
            //                                             SizedBox(width: 18.w,),
            //                                             Expanded(
            //                                               child: Column(
            //                                                 children: [
            //                                                   ListView.separated(
            //                                                     shrinkWrap: true,
            //                                                     physics: NeverScrollableScrollPhysics(),
            //                                                     itemBuilder: (context,offerProductOfferPieceSpecificIndex){
            //                                                       final offerProductOfferPieceSpecific = cartOffer.cartItemOfferProducts![productIndex].cartOfferProductSpecifics!.keys.toList()[offerProductOfferPieceSpecificIndex];
            //                                                       final selectedOption = cartOffer.cartItemOfferProducts![productIndex].cartOfferProductSpecifics![cartOffer.cartItemOfferProducts![productIndex].cartOfferProductSpecifics!.keys.toList()[offerProductOfferPieceSpecificIndex]][cartOffer.cartItemOfferProducts![productIndex].cartOfferProductSpecifics![cartOffer.cartItemOfferProducts![productIndex].cartOfferProductSpecifics!.keys.toList()[offerProductOfferPieceSpecificIndex]].keys.toList()[offerProductOfferPieceIndex]];
            //                                                       return ifTextBigThenSlide(text: "${offerProductOfferPieceSpecific.toString()} : ${selectedOption.toString()}", textSize: 14, isBold: true, isCustomizedColor: false, isCustomizedTheme: false,ifTextIsNotBig: TextPositionIfNotSliding.notCenter,);
            //                                                     },
            //                                                     separatorBuilder: (context,index)=> SizedBox(),
            //                                                     itemCount: cartOffer.cartItemOfferProducts![productIndex].cartOfferProductSpecifics!.length,
            //                                                   ),
            //                                                   if(cartOffer.cartItemOfferProducts![productIndex].cartOfferProductAdditions!.keys.toList().contains("$offerProductOfferPieceIndex"))
            //                                                     Row(
            //                                                       mainAxisAlignment: MainAxisAlignment.center,
            //                                                       children: [
            //                                                         Text("Additions",maxLines: 1,overflow: TextOverflow.ellipsis,style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold,fontSize: 14.r)),
            //                                                       ],
            //                                                     ),
            //                                                   if(cartOffer.cartItemOfferProducts![productIndex].cartOfferProductAdditions!.keys.toList().contains("$offerProductOfferPieceIndex"))
            //                                                     ListView.separated(
            //                                                       shrinkWrap: true,
            //                                                       physics: NeverScrollableScrollPhysics(),
            //                                                       itemBuilder: (context,offerProductOfferPieceAdditionIndex){
            //                                                         final offerProductOfferPieceAddition = cartOffer.cartItemOfferProducts![productIndex].cartOfferProductAdditions!["$offerProductOfferPieceIndex"].keys.toList()[offerProductOfferPieceAdditionIndex];
            //                                                         final selectedOption = cartOffer.cartItemOfferProducts![productIndex].cartOfferProductAdditions!["$offerProductOfferPieceIndex"][offerProductOfferPieceAddition];
            //                                                         return ifTextBigThenSlide(text: "$offerProductOfferPieceAddition : $selectedOption", textSize: 14, isBold: true, isCustomizedColor: false, isCustomizedTheme: false,ifTextIsNotBig: TextPositionIfNotSliding.notCenter,);
            //                                                       },
            //                                                       separatorBuilder: (context,index)=> SizedBox(),
            //                                                       itemCount: cartOffer.cartItemOfferProducts![productIndex].cartOfferProductAdditions!["$offerProductOfferPieceIndex"].length,
            //                                                     ),
            //                                                 ],
            //                                               ),
            //                                             ),
            //                                           ],
            //                                         ),
            //                                       ),
            //                                       fallback: (context)=> SizedBox(),
            //                                     ),
            //                                     separatorBuilder: (context,index)=> SizedBox(height: 8.h,) ,
            //                                     itemCount: cartOffer.cartItemOfferProducts![productIndex].cartOfferProductOfferPeaces!,
            //                                   ),
            //                                   fallback: (_)=> Column(
            //                                     children: [
            //                                       ListView.separated(
            //                                         shrinkWrap: true,
            //                                         physics: NeverScrollableScrollPhysics(),
            //                                         itemBuilder: (context,offerProductOfferPieceSpecificIndex){
            //                                           final trz = cartOffer.cartItemOfferProducts![productIndex].cartOfferProductSpecifics!.keys.toList()[offerProductOfferPieceSpecificIndex];
            //                                           final selectedOption = cartOffer.cartItemOfferProducts![productIndex].cartOfferProductSpecifics![cartOffer.cartItemOfferProducts![productIndex].cartOfferProductSpecifics!.keys.toList()[offerProductOfferPieceSpecificIndex]][cartOffer.cartItemOfferProducts![productIndex].cartOfferProductSpecifics![cartOffer.cartItemOfferProducts![productIndex].cartOfferProductSpecifics!.keys.toList()[offerProductOfferPieceSpecificIndex]].keys.toList()[0]];
            //                                           return ifTextBigThenSlide(text: "${trz.toString()} : ${selectedOption.toString()}", textSize: 14, isBold: true, isCustomizedColor: false, isCustomizedTheme: false,ifTextIsNotBig: TextPositionIfNotSliding.notCenter,);
            //                                         },
            //                                         separatorBuilder: (context,index)=> SizedBox(),
            //                                         itemCount: cartOffer.cartItemOfferProducts![productIndex].cartOfferProductSpecifics!.length,
            //                                       ),
            //                                       ConditionalBuilder(
            //                                         condition: cartOffer.cartItemOfferProducts![productIndex].cartOfferProductAdditions!.isNotEmpty,
            //                                         builder: (_)=> Column(
            //                                           children: [
            //                                             Row(
            //                                               mainAxisAlignment: MainAxisAlignment.center,
            //                                               children: [
            //                                                 Text("Additions",maxLines: 1,overflow: TextOverflow.ellipsis,style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold,fontSize: 14.r)),
            //                                               ],
            //                                             ),
            //                                             ListView.separated(
            //                                               shrinkWrap: true,
            //                                               physics: NeverScrollableScrollPhysics(),
            //                                               itemBuilder: (context,offerProductOfferPieceAdditionIndex){
            //                                                 final offerProductOfferPieceAddition = cartOffer.cartItemOfferProducts![productIndex].cartOfferProductAdditions!["0"].keys.toList()[offerProductOfferPieceAdditionIndex];
            //                                                 final selectedOption = cartOffer.cartItemOfferProducts![productIndex].cartOfferProductAdditions!["0"][cartOffer.cartItemOfferProducts![productIndex].cartOfferProductAdditions!["0"].keys.toList()[offerProductOfferPieceAdditionIndex]];
            //                                                 return ifTextBigThenSlide(text: "$offerProductOfferPieceAddition : $selectedOption", textSize: 14, isBold: true, isCustomizedColor: false, isCustomizedTheme: false,ifTextIsNotBig: TextPositionIfNotSliding.notCenter,);
            //                                               },
            //                                               separatorBuilder: (context,index)=> SizedBox(),
            //                                               itemCount: cartOffer.cartItemOfferProducts![productIndex].cartOfferProductAdditions!["0"].keys.toList().length,
            //                                             ),
            //                                           ],
            //                                         ),
            //                                         fallback: (_)=> SizedBox(),
            //                                       ),
            //                                     ],
            //                                   ),
            //                                 ),
            //                               ],
            //                             )
            //                         ],
            //                       ),
            //                     ),
            //                   ),
            //                 ],
            //               ),
            //             ),
            //           ),
            //         ],
            //       ),
            //       separatorBuilder: (context,index)=>SizedBox(width: 10.w,),
            //       itemCount: cartOffer.cartItemOfferProducts!.length,
            //     )
            // ),
            Padding(
              padding: EdgeInsetsDirectional.only(start: 8.r, end: 8.r),
              child: Row(
                children: [
                  Text(
                    "Notes : ",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.font14Regular(context: navigateContext),
                  ),
                  Expanded(
                    child: IfTextBigThenSlide(
                      text: cartOffer.cartOfferEntity.itemNotes == null
                          ? "No notes added"
                          : cartOffer.cartOfferEntity.itemNotes!,
                      textStyle:
                          TextStyles.font14Regular(
                            context: navigateContext,
                          ).copyWith(
                            color: /* cartOffer.cartOfferEntity.itemNotes == null ? ColorManager.grey(context: navigateContext) : */
                                ColorManager.appMainColor(
                                  context: navigateContext,
                                ),
                          ),
                      ifTextIsNotBig: TextPositionIfNotSliding.notCenter,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: 8.r,
                end: 8.r,
                bottom: 8.r,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${cartOffer.cartOfferEntity.itemQuantity} ${cartOffer.cartOfferEntity.itemQuantity == 1 ? "piece" : "pieces"}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.font18Bold(context: navigateContext),
                      ),
                      ConditionalBuilder(
                        condition:
                            AppConstants.offerDateInlineCondition(
                                  theOffer: cartOffer,
                                ) ==
                                AppConstants.expiredText ||
                            AppConstants.offerDateInlineCondition(
                                  theOffer: cartOffer,
                                ) ==
                                AppConstants.untilStocksLastText,
                        builder: (_) => Text(
                          AppConstants.offerDateInlineCondition(
                            theOffer: cartOffer,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.font21Bold(context: navigateContext)
                              .copyWith(
                                color: /* AppConstants.offerDateInlineCondition(theOffer: cartOffer) == AppConstants.expiredText ?
                            ColorManager.grey(context: navigateContext)
                                :*/ ColorManager.appMainColor(
                                  context: navigateContext,
                                ),
                              ),
                        ),
                        fallback: (_) => StreamBuilder<int>(
                          stream: Stream.periodic(
                            const Duration(seconds: 1),
                            (count) => count,
                          ),
                          builder: (context, snapshot) {
                            return Text(
                              AppConstants.offerDateInlineCondition(
                                theOffer: cartOffer,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  TextStyles.font21Bold(
                                    context: navigateContext,
                                  ).copyWith(
                                    color: /* AppConstants.offerDateInlineCondition(theOffer: cartOffer) == AppConstants.expiredText ?
                                ColorManager.grey(context: navigateContext)
                                    :*/ ColorManager.appMainColor(
                                      context: navigateContext,
                                    ),
                                  ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IfTextBigThenSlide(
                        text: "${oldPrice.toStringAsFixed(1)} EGP",
                        textStyle:
                            TextStyles.font14Bold(
                              context: navigateContext,
                            ).copyWith(
                              color: ColorManager.appMainColor(
                                context: navigateContext,
                              ),
                              decoration: TextDecoration.lineThrough,
                              decorationColor: Colors.red,
                              decorationThickness: 2.5,
                            ),
                        ifTextIsNotBig: TextPositionIfNotSliding.notCenter,
                      ),
                      IfTextBigThenSlide(
                        text: "${newPrice.toStringAsFixed(1)} EGP",
                        textStyle: TextStyles.font18Bold(
                          context: navigateContext,
                        ),
                        ifTextIsNotBig: TextPositionIfNotSliding.notCenter,
                      ),
                    ],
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
