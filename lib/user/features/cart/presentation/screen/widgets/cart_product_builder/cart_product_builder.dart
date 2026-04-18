import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/core/utils/color_manager.dart';

import '../../../../../../core/components/if_text_big_then_slide.dart';
import '../../../../domain/entities/cart_item_with_real_values.dart';
import '../../../controller/cart_cubit.dart';
import '../../../controller/cart_states.dart';

class CartProductBuilder extends StatelessWidget {
  final CartProductWithRealValues cartProduct;
  const CartProductBuilder({super.key, required this.cartProduct});

  @override
  Widget build(BuildContext navigateContext) {
    CartCubit cubit = navigateContext.read<CartCubit>();

    final double totalPrice;

    final num productPrice =
        cartProduct.productWithRealValues.productEntity.productPrice;
    final int productQuantity = cartProduct.cartProductEntity.itemQuantity;
    final double productAdditionsTotalPrice = cartProduct
        .cartProductEntity
        .productAdditions
        .values
        .fold(0.0, (sum, price) => sum + price);

    totalPrice = (productPrice + productAdditionsTotalPrice) * productQuantity;

    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            // gradient: LinearGradient(
            //   colors: isDarkTheme
            //       ? [darkItemColor.withOpacity(0.95), Colors.black]
            //       : [Colors.white, lightItemColor.withOpacity(0.9)],
            //   begin: Alignment.topLeft,
            //   end: Alignment.bottomRight,
            // ),
            color: ColorManager.appMainColorReverse(context: navigateContext),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              width: 0.5,
              color: ColorManager.appMainColor(context: navigateContext),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAliasWithSaveLayer,
          child: Padding(
            padding: EdgeInsets.all(8.0.r),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 110.h,
                  width: 110.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  child: CachedNetworkImage(
                    imageUrl: cartProduct
                        .productWithRealValues
                        .productEntity
                        .productImages![0],
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Center(
                      child: Platform.isIOS
                          ? CupertinoActivityIndicator()
                          : CircularProgressIndicator(),
                    ),
                    errorWidget: (context, url, error) => Center(
                      child: Icon(
                        Icons.broken_image,
                        size: 25.r,
                        color: ColorManager.grey(context: navigateContext),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10.r),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: IfTextBigThenSlide(
                              text: cartProduct
                                  .productWithRealValues
                                  .productEntity
                                  .productName,
                              textStyle: TextStyles.font18Bold(
                                context: navigateContext,
                              ),
                              ifTextIsNotBig:
                                  TextPositionIfNotSliding.notCenter,
                            ),
                          ),
                          SizedBox(width: 10.r),
                          SizedBox(
                            height: 30.r,
                            width: 30.r,
                            child: BlocSelector<CartCubit, CartStates, bool>(
                              selector: (CartStates state) =>
                                  state.isDeletingItemsMap[cartProduct
                                      .cartProductEntity
                                      .cartItemId] ??
                                  false,
                              builder:
                                  (
                                    BuildContext isRemovingBuilderContext,
                                    bool isRemoving,
                                  ) {
                                    return ConditionalBuilder(
                                      condition: isRemoving,
                                      builder: (_) =>
                                          CircularProgressIndicator(),
                                      fallback: (context) => GestureDetector(
                                        onTap: () {
                                          cubit.removeItemFromCart(
                                            itemId: cartProduct
                                                .cartProductEntity
                                                .cartItemId!,
                                          );
                                        },
                                        child: Container(
                                          padding: EdgeInsets.all(4.r),
                                          decoration: BoxDecoration(
                                            color: ColorManager.appMainColor(
                                              context: context,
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
                                            color:
                                                ColorManager.appMainColorReverse(
                                                  context: context,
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
                      ConditionalBuilder(
                        condition: cartProduct
                            .cartProductEntity
                            .productSpecifies
                            .isNotEmpty,
                        builder: (_) => Column(
                          children: [
                            SizedBox(height: 6.h),
                            ListView.separated(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemBuilder: (con, index) => IfTextBigThenSlide(
                                text:
                                    "${cartProduct.cartProductEntity.productSpecifies.keys.toList()[index]} : ${cartProduct.cartProductEntity.productSpecifies[cartProduct.cartProductEntity.productSpecifies.keys.toList()[index]]!}",
                                textStyle: TextStyles.font18Bold(context: con),
                                ifTextIsNotBig:
                                    TextPositionIfNotSliding.notCenter,
                              ),
                              separatorBuilder: (context, index) => SizedBox(),
                              itemCount: cartProduct
                                  .cartProductEntity
                                  .productSpecifies
                                  .length,
                            ),
                          ],
                        ),
                        fallback: (_) => SizedBox(),
                      ),
                      ConditionalBuilder(
                        condition: cartProduct
                            .cartProductEntity
                            .productAdditions
                            .isNotEmpty,
                        builder: (con) => Column(
                          children: [
                            SizedBox(height: 6.h),
                            Text(
                              "Additions : ",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyles.font18Bold(context: con),
                            ),
                            Row(
                              children: [
                                SizedBox(width: 15),
                                Expanded(
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    itemBuilder: (context, index) =>
                                        IfTextBigThenSlide(
                                          text:
                                              "${cartProduct.cartProductEntity.productAdditions.keys.toList()[index]} : ${cartProduct.cartProductEntity.productAdditions[cartProduct.cartProductEntity.productAdditions.keys.toList()[index]]} EGP",
                                          textStyle: TextStyles.font18Bold(
                                            context: context,
                                          ),
                                          ifTextIsNotBig:
                                              TextPositionIfNotSliding
                                                  .notCenter,
                                        ),
                                    separatorBuilder: (context, index) =>
                                        SizedBox(),
                                    itemCount: cartProduct
                                        .cartProductEntity
                                        .productAdditions
                                        .length,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        fallback: (_) => SizedBox(),
                      ),
                      SizedBox(height: 6.h),
                      Row(
                        children: [
                          Text(
                            "Notes : ",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyles.font16Bold(
                              context: navigateContext,
                            ),
                          ),
                          Expanded(
                            child: IfTextBigThenSlide(
                              text:
                                  cartProduct.cartProductEntity.itemNotes ==
                                      null
                                  ? "No notes added"
                                  : cartProduct.cartProductEntity.itemNotes!,
                              textStyle:
                                  TextStyles.font16Bold(
                                    context: navigateContext,
                                  ).copyWith(
                                    color: /* cartProduct.cartProductEntity.itemNotes == null ? ColorManager.grey(context: navigateContext) : */
                                        ColorManager.appMainColor(
                                          context: navigateContext,
                                        ),
                                  ),
                              ifTextIsNotBig:
                                  TextPositionIfNotSliding.notCenter,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        "${cartProduct.cartProductEntity.itemQuantity} ${cartProduct.cartProductEntity.itemQuantity == 1 ? "piece" : "pieces"}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.font18Bold(context: navigateContext),
                      ),
                      SizedBox(height: 6.h),
                      Row(
                        children: [
                          Text(
                            "price : ",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyles.font18Bold(
                              context: navigateContext,
                            ),
                          ),
                          Expanded(
                            child: IfTextBigThenSlide(
                              text: "${totalPrice.toStringAsFixed(1)} EGP",
                              textStyle: TextStyles.font18Bold(
                                context: navigateContext,
                              ),
                              ifTextIsNotBig:
                                  TextPositionIfNotSliding.notCenter,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
