import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/core/components/after_loading_custom_widget.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/features/cart/presentation/controller/cart_cubit.dart';
import 'package:shopping/user/features/cart/presentation/controller/cart_states.dart';
import 'package:shopping/user/features/cart/presentation/screen/widgets/cart_product_builder.dart';

import '../../../../core/utils/color_manager.dart';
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
        isLoading: (CartStates state) => state.startLoading is Loading,
        loadingTitle: (CartStates state) => 'Loading your cart',
        loadingMessage: (CartStates state) => 'We’re retrieving your cart items.',
        failureTitle: (CartStates state) => 'Couldn’t load your cart',
        failureMessage: (CartStates state) =>
            state.startLoading is FailureLoading
                ? (state.startLoading as FailureLoading).message
                : null,
        refreshFunction: cubit.start,
        builder: (BuildContext pageContext, CartStates currentState) {
          return ConditionalBuilder(
            condition: cubit.cartProducts.isNotEmpty,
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
                                  final CartProductWithRealValues
                                  cartItem = cubit.cartProducts[index];
                                  return CartProductBuilder(
                                    cartProduct: cartItem,
                                  );
                                },
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: 8.h),
                                itemCount: cubit.cartProducts.length,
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
                              for (CartProductWithRealValues cartItem in cubit.cartProducts) {
                                final num productPrice = cartItem.productEntity.productPrice;
                                final int productQuantity =
                                    cartItem.cartProductEntity.productQuantity;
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
