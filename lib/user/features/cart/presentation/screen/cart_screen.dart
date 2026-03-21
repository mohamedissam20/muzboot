import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/shared/Themes/text_styles.dart';
import 'package:shopping/shared/components/after_loading_custom_widget.dart';
import 'package:shopping/shared/components/shared_button.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/real_values_abstract_class.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/offer/cart_offer_entity.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/product/cart_product_entity.dart';
import 'package:shopping/user/features/cart/presentation/controller/cart_cubit.dart';
import 'package:shopping/user/features/cart/presentation/controller/cart_states.dart';
import 'package:shopping/user/features/cart/presentation/screen/widgets/cart_offer_builder/cart_offer_builder.dart';
import 'package:shopping/user/features/cart/presentation/screen/widgets/cart_product_builder/cart_product_builder.dart';

import '../../../../../shared/Themes/color_manager.dart';
import '../../domain/entities/cart_item_with_real_values.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    CartCubit cubit = navigationContext.read<CartCubit>();
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            navigationContext.pop();
          },
          padding: EdgeInsetsDirectional.zero,
          icon: Icon(
            Icons.arrow_back_ios,
            size: 24.r,
            color: ColorManager.themeReverseColor(context: navigationContext),
          ),
        ),
        title: Text("Cart"),
      ),
      body: AfterLoadingCustomWidget<CartCubit, CartStates>(
        selector: (CartStates state) => state.startLoading,
        refreshFunction: cubit.start,
        builder: (BuildContext pageContext) {
          return ConditionalBuilder(
            condition: cubit.cartItems.isNotEmpty,
            builder: (_) => Padding(
              padding: EdgeInsetsDirectional.symmetric(horizontal: 8.r),
              child: RefreshIndicator(
                onRefresh: () async => cubit.start(),
                child: SingleChildScrollView(
                  physics: AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      BlocSelector<CartCubit, CartStates, int>(
                        selector: (CartStates state) =>
                            state.isDeletingItemsMap.length,
                        builder:
                            (BuildContext listBuilderContext, int cartLength) {
                              return ListView.separated(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemBuilder: (_, index) {
                                  final CartItemWithRealValuesAbstractClass
                                  cartItem = cubit.cartItems[index];
                                  if (cartItem
                                      is CartOfferWithRealProductValues) {
                                    return CartOfferBuilder(
                                      cartOffer: cartItem,
                                    );
                                  } else if (cartItem
                                      is CartProductWithRealValues) {
                                    return CartProductBuilder(
                                      cartProduct: cartItem,
                                    );
                                  } else {
                                    return SizedBox.shrink();
                                  }
                                },
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: 8.h),
                                itemCount: cubit.cartItems.length,
                              );
                            },
                      ),
                      SizedBox(height: 20.h),
                      Text(
                        ' Total price ',
                        style: TextStyles.font33Regular(context: pageContext),
                      ),
                      SizedBox(height: 1.h),
                      BlocSelector<CartCubit, CartStates, int>(
                        selector: (CartStates state) =>
                            state.isDeletingItemsMap.length,
                        builder:
                            (
                              BuildContext buttonBuilderContext,
                              int cartLength,
                            ) {
                              double totalPrices = 0;
                              for (CartItemWithRealValuesAbstractClass cartItem
                                  in cubit.cartItems) {
                                if (cartItem is CartProductWithRealValues) {
                                  final num productPrice = cartItem
                                      .productWithRealValues
                                      .productEntity
                                      .productPrice;
                                  final int productQuantity =
                                      cartItem.cartProductEntity.itemQuantity;
                                  final double productAdditionsTotalPrice =
                                      cartItem
                                          .cartProductEntity
                                          .productAdditions
                                          .values
                                          .fold(
                                            0.0,
                                            (sum, price) => sum + price,
                                          );

                                  totalPrices =
                                      totalPrices +
                                      (productPrice +
                                              productAdditionsTotalPrice) *
                                          productQuantity;
                                } else if (cartItem
                                    is CartOfferWithRealProductValues) {
                                  final num offerPrice = cartItem
                                      .offerWithRealProductsValues
                                      .offerNewPrice;
                                  final int offerQuantity =
                                      cartItem.cartOfferEntity.itemQuantity;
                                  final double
                                  offerAdditionsTotalPrice = cartItem
                                      .cartOfferEntity
                                      .offerProducts
                                      .fold(
                                        0.0,
                                        (sum, cartOfferProduct) =>
                                            sum +
                                            cartOfferProduct
                                                .productAdditions
                                                .values
                                                .fold(
                                                  0.0,
                                                  (sum2, additionsMap) =>
                                                      sum2 +
                                                      (additionsMap as Map)
                                                          .values
                                                          .fold(
                                                            0.0,
                                                            (sum3, price) =>
                                                                sum3 +
                                                                (price as num)
                                                                    .toDouble(),
                                                          ),
                                                ),
                                      );

                                  totalPrices =
                                      totalPrices +
                                      (offerPrice + offerAdditionsTotalPrice) *
                                          offerQuantity;
                                }
                              }
                              return Text(
                                ' ${totalPrices.toStringAsFixed(1)} EGP ',
                                style: TextStyles.font36Bold(
                                  context: buttonBuilderContext,
                                ),
                              );
                            },
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.symmetric(
                          vertical: 10.h,
                        ),
                        child: SharedButton(text: 'Checkout', func: () {}),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            fallback: (context) => Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(width: double.infinity),
                Text(
                  "No Items Yet",
                  style: TextStyles.font25Regular(
                    context: context,
                  ).copyWith(color: ColorManager.grey(context: context)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
