import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/view/widgets/add_product_to_cart_button.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/view/widgets/product_additions.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/view/widgets/product_back_and_like_row.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/view/widgets/product_counter.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/view/widgets/product_description.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/view/widgets/product_images.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/view/widgets/product_name.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/view/widgets/product_notes.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/view/widgets/product_price.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/view/widgets/product_reviews.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/view/widgets/product_specifies.dart';
import 'package:shopping/user/core/features/item/presentation/widgets/constants.dart';
import 'package:shopping/user/injection_container.dart' as di;
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/controller/select_product_cubit.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/controller/select_product_states.dart';
import 'package:shopping/user/core/utils/color_manager.dart';

WidgetBuilder productBottomSheetBuilder({
  required BuildContext pageContext,
  required ProductWithRealValues product,
}) {
  return (BuildContext bottomSheetBuilderContext) {
    return BlocProvider(
      create: (_) =>
          di.sl<SelectProductCubit>()
            ..start(product.productEntity.productPrice.toDouble()),
      child: BlocListener<SelectProductCubit, SelectProductStates>(
        listenWhen:
            (SelectProductStates oldState, SelectProductStates newState) =>
                newState is FinishSubmittingProduct,
        listener: (listenerContext, listenerState) => ItemConstants.listener(
          listenerContext,
          listenerState,
          pageContext,
          bottomSheetBuilderContext,
        ),
        child: Padding(
          padding: ItemConstants.getBottomPadding(bottomSheetBuilderContext),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProductImages(
                          images: product.productEntity.productImages,
                        ),
                        Padding(
                          padding: EdgeInsets.all(10.0.r),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ProductName(productName: product.productEntity.productName),
                              SizedBox(height: 8.r),
                              ProductDescription(productDescription: product.productEntity.productDescription),
                              SizedBox(height: 8.r),
                              ProductSpecifies(product: product),
                              ProductAdditions(product: product),
                              ProductCounter(product: product),
                              SizedBox(height: 8.r),
                              const ProductPrice(),
                              SizedBox(height: 8.r),
                              const ProductNotes(),
                              SizedBox(height: 8.r),
                              ProductReviews(product: product),
                              SizedBox(height: 6.r),
                              AddProductToCartButton(product: product),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  ProductBackAndLikeRow(product: product),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  };
}
