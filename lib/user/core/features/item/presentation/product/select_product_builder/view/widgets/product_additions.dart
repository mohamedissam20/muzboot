import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/controller/select_product_cubit.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/controller/select_product_states.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class ProductAdditions extends StatelessWidget {
  final ProductWithRealValues product;
  const ProductAdditions({super.key, required this.product});
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (product.productEntity.productAdditions.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Additions :",
                style: TextStyles.font18SemiBold(
                  context: context,
                ),
              ),
              SizedBox(height: 8.r),
              Wrap(
                spacing: 10.r,
                runSpacing: 10.r,
                children: List.generate(
                  product.productEntity.productAdditions.keys.toList().length,
                  (index) {
                    final key = product.productEntity.productAdditions.keys
                        .toList()[index];
                    final price = product.productEntity.productAdditions[key]!;
                    return BlocSelector<
                      SelectProductCubit,
                      SelectProductStates,
                      ({List<String> selectedAdditions, bool startLoading})
                    >(
                      selector: (state) => (
                        selectedAdditions: state.selectedAdditions,
                        startLoading: state.startLoading,
                      ),
                      builder:
                          (
                            context,
                            ({
                              List<String> selectedAdditions,
                              bool startLoading,
                            })
                            additionsModel,
                          ) {
                            final bool isSelected = additionsModel
                                .selectedAdditions
                                .contains(key);
                            return GestureDetector(
                              onTap: additionsModel.startLoading
                                  ? null
                                  : () => SelectProductCubit.get(
                                      context,
                                    ).selectAndUnselectAddition(key, price),
                              child: AnimatedContainer(
                                duration: Duration(milliseconds: 250),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.r,
                                  vertical: 10.r,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? ColorManager.appMainColor(
                                          context: context,
                                        )
                                      : ColorManager.appMainColorReverse(
                                          context: context,
                                        ),
                                  borderRadius: BorderRadius.circular(30.r),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 6.r,
                                      offset: Offset(0, 3.r),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      key,
                                      style:
                                          TextStyles.font16Regular(
                                            context: context,
                                          ).copyWith(
                                            color: isSelected
                                                ? ColorManager.themeSameColor(
                                                    context:
                                                        context,
                                                  )
                                                : ColorManager.themeReverseColor(
                                                    context:
                                                        context,
                                                  ),
                                            fontWeight: isSelected
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                          ),
                                    ),
                                    SizedBox(height: 4.r),
                                    Text(
                                      "${price.toStringAsFixed(1)} EGP",
                                      style:
                                          TextStyles.font14Regular(
                                            context: context,
                                          ).copyWith(
                                            color: isSelected
                                                ? ColorManager.themeSameColor(
                                                    context:
                                                        context,
                                                  )
                                                : ColorManager.themeReverseColor(
                                                    context:
                                                        context,
                                                  ),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                    );
                  },
                ),
              ),
            ],
          ),
        if (product.productEntity.productAdditions.isNotEmpty)
          SizedBox(height: 8.r),
      ],
    );
  }
}
